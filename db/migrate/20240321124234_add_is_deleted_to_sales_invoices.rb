class AddIsDeletedToSalesInvoices < ActiveRecord::Migration[7.0]
  def change
    add_column :sales_invoices, :is_deleted, :boolean, default: false
  end
end
