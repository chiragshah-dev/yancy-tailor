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
    csv = CSV.parse(csv_text, :headers => true)
    obj = []
    csv.each do |row|
      if Customer.where(mobile: row.to_hash["mobile"]).present?
        next
      end
      obj << Customer.new(name: row.to_hash["name"], mobile: row.to_hash["mobile"], address: row.to_hash["address"], city: row.to_hash["city"], state: row.to_hash["state"], country: row.to_hash["country"])
    end
    Customer.import(obj)
    flash[:notice] = "Data Imported Succesfully"
    # redirect_to customers_path, notice: "Data Imported Succesfully"
  end

  private

  def customer_params
    params.require(:customer).permit(:name, :address, :mobile, :city, :state, :country, :alternative_mobile)
  end

end