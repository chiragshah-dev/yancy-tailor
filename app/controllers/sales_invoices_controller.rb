class SalesInvoicesController < ApplicationController
    before_action :set_sales_invoice, only: [:destroy, :edit, :update, :update_status]

    def index
        if params[:filter_type] == "Today"
            start_of_day = DateTime.now.beginning_of_day
            end_of_day = DateTime.now.end_of_day
            @sales_invoices = SalesInvoice.where(is_deleted: false, delievery_date: start_of_day..end_of_day).paginate( page: params[:page], per_page: 5).order("created_at DESC")
        elsif params[:filter_type] == "Month"
            start_of_month = Time.zone.now.beginning_of_month
            end_of_month = Time.zone.now.end_of_month
            @sales_invoices = SalesInvoice.where(is_deleted: false, delievery_date: start_of_month..end_of_month).paginate( page: params[:page], per_page: 5).order("created_at DESC")
        else
            @sales_invoices = SalesInvoice.where(is_deleted: false).paginate( page: params[:page], per_page: 5).order("created_at DESC")
        end
    end

    def show
        @sales_invoice = SalesInvoice.find(params[:id])
        @particulars = Particular.all
    end

    def new
        @sales_invoice = SalesInvoice.new
        @sales_invoice.sales_invoice_items.build
        @sales_invoice.invoice_number = next_invoice_number
        @particulars = Particular.all
        @customers = Customer.pluck(:name, :mobile, :id)
    end

    def create
        @sales_invoice = SalesInvoice.new(sales_invoices_params)
        if @sales_invoice.save
            redirect_to sales_invoices_path, notice: "Invoice created successfully"
        else
            redirect_back(fallback_location: root_path, flash: { error: @sales_invoice.errors.full_messages.join(', ') } )
        end
    end
    def edit
        @particulars = Particular.all
        @customers = Customer.pluck(:name, :mobile, :id)
    end

    def update
        paid_amount = @sales_invoice.customer_payments.sum(:payment_amount).to_f
        if @sales_invoice.update(sales_invoices_params)
          redirect_to sales_invoices_path, notice: "Invoice updated successfully"
        else
          redirect_back(fallback_location: root_path, flash: { error: @sales_invoice.errors.full_messages.join(', ') } )
        end
    end

    def destroy
        @sales_invoice.update(is_deleted: true)
        redirect_to sales_invoices_path, notice: "Invoice deleted successfully"
    end

    def customers_list
        term = params[:term].downcase
        @customers = Customer.where('lower(name) ILIKE ? OR lower(mobile) ILIKE ?', "%#{term.downcase.gsub(/\s+/, '%')}%", "%#{term}%")
        render json: @customers.pluck(:name, :mobile, :id)
    end

    def generate_pdf
        @invoice = SalesInvoice.find(params[:id])
        respond_to do |format|
          format.html
          format.pdf do
            render pdf: "Invoice",
                   page_size: 'A4',
                   page_height: '9in',
                   page_width: '13in',
                   template: "sales_invoices/print_pdf",
                   formats: [:html],
                   disposition: :inline,
                   layout: 'pdf'
          end
        end
    end
    def generate_customer_pdf
        @invoice = SalesInvoice.find(params[:id])
        respond_to do |format|
          format.html
          format.pdf do
            render pdf: "Invoice",
                   page_size: 'A4',
                   page_height: '9in',
                   page_width: '13in',
                   template: "sales_invoices/customer_print_pdf",
                   formats: [:html],
                   disposition: :inline,
                   layout: 'pdf'
          end
        end
    end

    def update_status
        if @sales_invoice.update(status: params[:status])
          render json: { message: "Status Updated successfully"}
        else
          redirect_back(fallback_location: root_path, flash: { error: @sales_invoice.errors.full_messages.join(', ') } )
        end
    end

    private

    def set_sales_invoice
        @sales_invoice = SalesInvoice.find(params[:id])
    end

    def sales_invoices_params
        params.require(:sales_invoice).permit(:invoice_number, :bill_date, :trial_date, :delievery_date, :advance_amount, :discount_amount, :total_amount, :customer_id, sales_invoice_items_attributes: [:id, :qty, :price, :amount, :particular_id, :_destroy])
    end

    def next_invoice_number
        # Fetch the latest invoice number from the database
        latest_invoice = SalesInvoice.order(:invoice_number).last
        latest_invoice_number = latest_invoice.invoice_number.to_i if latest_invoice
        # Increment the latest invoice number by 1
        latest_invoice_number ? latest_invoice_number + 1 : 1
      end
end
    