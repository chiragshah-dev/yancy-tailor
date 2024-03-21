require "will_paginate"
require "csv"
class CustomersController < ApplicationController

  def index
    @customers = Customer.paginate( page: params[:page], per_page: 5).order("created_at DESC")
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
    customer = CustomerService.set_customer(params)
    @customer = CustomerService.update(customer_params, customer)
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
    
    if @customer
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
    csv_text = params[:file].read
    csv = CSV.parse(csv_text, headers: true)
    obj = []

    csv.each do |row|
      next if Customer.where(mobile: row.to_hash["mobile"]).present?

      obj << Customer.new(name: row.to_hash["name"], mobile: row.to_hash["mobile"], address: row.to_hash["address"], city: row.to_hash["city"], state: row.to_hash["state"], country: row.to_hash["country"])
    end

    @imported_data = Customer.import(obj)
    @failed_customer_record = @imported_data.failed_instances
    @all_count = csv.size
    @failed_count = @imported_data.failed_instances.size
    @success_count = @all_count - @failed_count
    @all_success = @failed_count.zero?

    if @failed_customer_record.any?
      respond_to do |format|
        format.js { render json: { failed_customer_record: @failed_customer_record, all_count: @all_count, failed_count: @failed_count, success_count: @success_count, all_success: @all_success } }
      end
      flash[:notice] = "Failed customer record exported successfully"
    else
      respond_to do |format|
        format.js { render json: { failed_customer_record: @failed_customer_record, all_count: @all_count, failed_count: @failed_count, success_count: @success_count, all_success: @all_success } }
      end
      flash[:notice] = "Customer record imported successfully"
    end
  end

  def download_failed_records
    failed_records = JSON.parse(params[:failed_records])
    filtered_hash_array = failed_records.map do |hash|
      hash.select { |key, _| ['name', 'mobile', 'address', 'city', 'state', 'country'].include?(key) }
    end

    respond_to do |format|
      format.csv do
        # Generate CSV content for failed records
        csv_data = CSV.generate(headers: true) do |csv|
          # Add headers
          csv << ["name", "mobile", "address", "city", "state", "country"]
      
          # Iterate over each hash and write values to CSV
          filtered_hash_array.each do |record|
            csv << record.values_at("name", "mobile", "address", "city", "state", "country")
          end
        end
  
        # Send CSV file to the user
        send_data csv_data, filename: "failed_records_#{Time.now.strftime('%Y%m%d_%H%M%S')}.csv"
      end
    end
  end

  private

  def customer_params
    params.require(:customer).permit(:name, :address, :mobile, :city, :state, :country, :alternative_mobile)
  end
end
