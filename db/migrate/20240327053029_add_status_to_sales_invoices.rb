class AddStatusToSalesInvoices < ActiveRecord::Migration[7.0]
  def change
    add_column :sales_invoices, :status, :integer, default: 0
  end
end
