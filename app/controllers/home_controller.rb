class HomeController < ApplicationController
#   skip_before_action :authenticate_user!

  def index
    if params[:start_date].present? && params[:to_date].present?
      start_of_day = params[:start_date].to_date.beginning_of_day
      end_of_day = params[:to_date].to_date.end_of_day
      @delivery_status = SalesInvoice.includes(:customer).where(is_deleted: false, delievery_date: start_of_day..end_of_day)
    else
      start_of_day = DateTime.now.beginning_of_day
      end_of_day = DateTime.now.end_of_day
      @delivery_status = SalesInvoice.includes(:customer).where(is_deleted: false, delievery_date: start_of_day..end_of_day)
      @sales_invoices = SalesInvoice.where(is_deleted: false, bill_date: start_of_day..end_of_day)
    end
    
    start_of_day = DateTime.now.beginning_of_day
    end_of_day = DateTime.now.end_of_day
    start_of_month = Time.zone.now.beginning_of_month
    end_of_month = Time.zone.now.end_of_month
    @customers_count = Customer.count
    @today_count = SalesInvoice.where(is_deleted: false, delievery_date: start_of_day..end_of_day).count
    @month_count = SalesInvoice.where(is_deleted: false, delievery_date: start_of_month..end_of_month).count
  end

  def get_sales_invoice
    start_of_day = params[:start_date].to_date.beginning_of_day
    end_of_day = params[:to_date].to_date.end_of_day
    @sales_invoices = SalesInvoice.where(is_deleted: false, bill_date: start_of_day..end_of_day)
  end
end
