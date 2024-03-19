class CustomerPaymentsController < ApplicationController
	before_action :set_customer_payment, only:[:edit, :update, :show, :destroy]
	def index
    @customer_payments = CustomerPayment.paginate( page: params[:page], per_page: 5).order("created_at DESC")
  end

  def new
    sales_invoice = SalesInvoice.find(params[:id])
    @customer_payment = sales_invoice.customer_payments.new
  end

  def create
    sales_invoice = SalesInvoice.find(params[:customer_payment][:sales_invoice_id])
    @customer_payment = sales_invoice.customer_payments.create(customer_payment_params)
    sales_invoice.update(total_amount: (sales_invoice.total_amount.to_f - params[:customer_payment][:payment_amount].to_f))
    if @customer_payment
      redirect_to sales_invoices_path, notice: "customer payment created successfully"
    else
      redirect_back(fallback_location: root_path, flash: { error: @customer_payment.errors.full_messages.join(', ') } )
    end
  end

  def edit
  end

  def update
    customer_payment = customer_paymentService.set_customer_payment(params)
    @customer_payment = customer_paymentService.update(customer_payment_params, customer_payment)
    if @customer_payment
      redirect_to customer_payments_path, notice: "customer payment updated successfully"
    else
      redirect_back(fallback_location: root_path, flash: { error: @customer_payment.errors.full_messages.join(', ') } )
    end
  end

  def show
  end

  def destroy
    @customer_payment.destroy
    redirect_to customer_payments_path, notice: "customer payment deleted successfully"
  end

  private

  def set_customer_payment
  	@customer_payment = CustomerPayment.find(params[:id])
  end

  def customer_payment_params
    params.require(:customer_payment).permit(:payment_date, :payment_amount, :payment_mode, :cheque_number)
  end
end