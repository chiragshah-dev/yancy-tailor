require "will_paginate"
class CustomerService

  def self.set_customer(params)
    @customer = Customer.find(params[:id])
  end
 
  def self.all_customer
    @customers = Customer.paginate( page: params[:page])
  end

  def self.create(params)
    @customer = Customer.new(params)
    if @customer.save
      @customer
    else
      customer
    end
  end

  def self.update(params, customer)
    if @customer = customer.update(params)
      customer
    else
      customer
    end
  end

  def self.destroy(customer)
    begin
      if customer.destroy
        true
      else
        false
      end
    rescue ActiveRecord::InvalidForeignKey => e
      Rails.logger.error "Foreign key violation error: #{e.message}"
      false
    end
  end

end