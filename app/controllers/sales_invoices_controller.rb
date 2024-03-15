class SalesInvoicesController < ApplicationController
    before_action :set_sales_invoice, only: [:destroy, :edit, :update]

    def index
        @sales_invoices = SalesInvoice.paginate( page: params[:page], per_page: 5).order("created_at DESC")
    end

    def new
        @sales_invoice = SalesInvoice.new
        @sales_invoice.sales_invoice_items.build
        @sales_invoice.invoice_number = next_invoice_number
        @particulars = Particular.all
    end

    def create
        @sales_invoice = SalesInvoice.new(sales_invoices_params)
        if @sales_invoice.save
            redirect_to sales_invoices_path, notice: "employee created successfully"
        else
            redirect_back(fallback_location: root_path, flash: { error: @sales_invoice.errors.full_messages.join(', ') } )
        end
    end
    def edit
        @particulars = Particular.all
    end

    def update
        if @sales_invoice.update(sales_invoices_params)
          redirect_to sales_invoices_path, notice: "sales invoice updated successfully"
        else
          redirect_back(fallback_location: root_path, flash: { error: @sales_invoice.errors.full_messages.join(', ') } )
        end
    end

    def destroy
        @sales_invoice.destroy
        redirect_to sales_invoices_path, notice: "Sales Invoices deleted successfully"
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
                   template: "sales_invoices/print_pdf",
                   formats: [:html],
                   disposition: :inline,
                   layout: 'pdf'
          end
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
    