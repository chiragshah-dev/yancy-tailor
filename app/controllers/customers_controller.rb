require "will_paginate"
require "csv"
require 'roo'
require 'axlsx'
class CustomersController < ApplicationController

  def index
    @search_text = params[:search_text]&.downcase
    @customers = Customer.where('lower(name) ILIKE ? OR lower(mobile) ILIKE ?', "%#{@search_text&.downcase&.gsub(/\s+/, '%')}%", "%#{@search_text}%").paginate(page: params[:page], per_page: 5).order("created_at DESC")
  end

  def new
    @customer = Customer.new
    @particulars = Particular.all
    @customer.customer_particulars.build
  end

  def create
    @customer = Customer.new(customer_params)

    if @customer.save
      if params[:particulars_ids].present?
        particulars = Particular.find(JSON.parse(params[:particulars_ids]))
        particulars.each do |particular|
          @customer_particulars = @customer.customer_particulars.new(particular_id: particular.id)
          measurement_hash = Hash.new
          particular.measurement.each do |measurement|
            measurement_hash["#{measurement}"] = params[:"#{particular.name}_#{measurement}"]
          end
          @customer_particulars.particular_detail = measurement_hash
        end
      end
      redirect_to customers_path, notice: "Customer created successfully"
    else
      redirect_back(fallback_location: root_path, flash: { error: @customer.errors.full_messages.join(', ') } )
    end
  end

  def edit
    @customer = CustomerService.set_customer(params)
    @particulars = Particular.all
  end

  def update
    @customer = CustomerService.set_customer(params)
    if @customer.update(customer_params)
      particulars = Particular.find(JSON.parse(params[:particulars_ids]).map{|i| i.to_i}.uniq)
      particulars.each do |particular|
        measurement_hash = Hash.new
        particular.measurement.each do |measurement|
          measurement_hash["#{measurement}"] = params[:"#{particular.name}_#{measurement}"]
        end
        customer_particulars = @customer.customer_particulars.find_by(particular_id: particular.id)
        if customer_particulars.present?
          customer_particulars.update(particular_detail: measurement_hash)
        else
          @customer.customer_particulars.create(particular_id: particular.id, particular_detail: measurement_hash)
        end
      end
      redirect_to customers_path, notice: "Customer updated successfully"
    else
      redirect_back(fallback_location: root_path, flash: { error: @customer.errors.full_messages.join(', ') } )
    end
  end

  def show
    @customer = CustomerService.set_customer(params)
  end

  def destroy
    customer = CustomerService.set_customer(params)
    @customer = CustomerService.destroy(customer)
    if @customer
      redirect_to customers_path, notice: "Customer deleted successfully"
    else
      redirect_to customers_path, notice: "Customer can't be deleted"
    end
  end

  def import_customers
    if params[:file].content_type == "text/csv" || params[:file].content_type == "application/vnd.ms-excel"
      csv_text = params[:file].read
      csv = CSV.parse(csv_text, headers: true)
    elsif params[:file].content_type == "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
      xlsx = Roo::Excelx.new(params[:file].path)
      headers = xlsx.sheet(0).row(1)
      csv = []
      (2..xlsx.sheet(0).last_row).each do |i|
        row = Hash[[headers, xlsx.sheet(0).row(i)].transpose]
        csv << row
      end
    else
      # Handle unsupported file type
      return []
    end
  
    obj = []
  
    csv.each do |row|
      next if Customer.where(mobile: row["mobileno"]).present?
  
      obj << Customer.new(name: row["cname"], address: row["address1"], city: row["city"], mobile: row["mobileno"], alternative_mobile: row["alternatemono"], state: row["state1"])
    end
    obj = obj.uniq { |customer| customer.mobile }

    # @imported_data = Customer.import(obj)
    # @failed_customer_record = @imported_data.failed_instances
    # @all_count = csv.size
    # @failed_count = @imported_data.failed_instances.size
    # @success_count = @all_count - @failed_count
    # @all_success = @failed_count.zero?

    @imported_data = Customer.import(obj)
    @failed_customer_record = @imported_data.failed_instances
    @all_count = csv.size
    @success_count = @imported_data.ids.size
    @failed_count = csv.size - @imported_data.ids.size
    @all_success = @failed_count.zero?

    if @failed_customer_record.any?
      respond_to do |format|
        format.js { render json: { failed_customer_record: @failed_customer_record, all_count: @all_count, failed_count: @failed_count, success_count: @success_count, all_success: @all_success } }
      end
      # flash[:notice] = "Failed customer record downloaded successfully"
    else
      respond_to do |format|
        format.js { render json: { failed_customer_record: @failed_customer_record, all_count: @all_count, failed_count: @failed_count, success_count: @success_count, all_success: @all_success } }
      end
      flash[:notice] = "All customer record imported successfully"
    end
  end

  def download_failed_records
    failed_records_params = params[:failed_records]
    failed_records = []
  
    # Convert ActionController::Parameters object into a hash
    params[:failed_records].each do |record|
      converted_record = {
        "name" => record[:name],
        "address" => record[:address],
        "city" => record[:city],
        "mobile" => record[:mobile],
        "alternative_mobile" => record[:alternative_mobile],
        "state" => record[:state]
      }
  
      # Add the converted record to the array
      failed_records << converted_record
    end
  
    @filtered_hash_array = failed_records.map do |hash|
      hash.select { |key, _| ['name', 'address', 'city', 'mobile', 'alternative_mobile', 'state'].include?(key) }
    end
  
    respond_to do |format|
      format.csv do
        # Generate CSV content for failed records
        csv_data = CSV.generate(headers: true) do |csv|
          # Add headers
          csv << ["cname", "address1", "city", "mobileno", "alternatemono", "state1"]
      
          # Iterate over each hash and write values to CSV
          @filtered_hash_array.each do |record|
            csv << record.values_at('name', 'address', 'city', 'mobile', 'alternative_mobile', 'state')
          end
        end

        send_data csv_data, filename: "failed_records_#{Time.now.strftime('%Y%m%d_%H%M%S')}.csv", type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
      end
    end
  end

  def measurement_pdf
    @customer = Customer.find(params[:customer_id])
    @customer_particulars = CustomerParticular.where(customer_id: @customer.id, particular_id: params[:selected_ids])
    @particulars = Particular.where(id: params[:selected_ids])
    respond_to do |format|
      format.html
      format.pdf do
        render pdf: "Invoice",
               page_size: 'A4',
               page_height: '9in',
               page_width: '13in',
               template: "customers/measurement_pdf",
               formats: [:html],
               disposition: :inline,
               layout: 'pdf'
      end
    end
  end

  private

  def customer_params
    params.require(:customer).permit(:name, :address, :mobile, :city, :state, :country, :alternative_mobile)
  end
end
