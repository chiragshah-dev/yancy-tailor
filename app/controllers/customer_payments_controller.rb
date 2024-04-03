class CustomerPaymentsController < ApplicationController
	before_action :set_customer_payment, only:[:edit, :update, :show, :destroy]

  def index
    @search_text = params[:search_text]&.downcase
    @customer_payments = CustomerPayment.joins(sales_invoice: :customer)
                                      .where('lower(customers.name) ILIKE ? OR lower(customers.mobile) ILIKE ?', "%#{@search_text&.downcase&.gsub(/\s+/, '%')}%", "%#{@search_text}%")
                                      .paginate(page: params[:page], per_page: 5)
                                      .order(created_at: :desc)
  end

  def new
    sales_invoice = SalesInvoice.find(params[:id])
    @customer_payment = sales_invoice.customer_payments.new
  end

  def create
    sales_invoice = SalesInvoice.find(params[:customer_payment][:sales_invoice_id])
    @customer_payment = sales_invoice.customer_payments.create(customer_payment_params)
    if @customer_payment
      redirect_to sales_invoices_path, notice: "customer payment created successfully"
    else
      redirect_back(fallback_location: root_path, flash: { error: @customer_payment.errors.full_messages.join(', ') } )
    end
  end

  private

  def set_customer_payment
  	@customer_payment = CustomerPayment.find(params[:id])
  end

  def customer_payment_params
    params.require(:customer_payment).permit(:payment_date, :payment_amount, :payment_mode, :cheque_number)
  end
end