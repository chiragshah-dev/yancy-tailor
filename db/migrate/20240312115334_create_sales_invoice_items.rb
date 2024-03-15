class CreateSalesInvoiceItems < ActiveRecord::Migration[7.0]
  def change
    create_table :sales_invoice_items do |t|
      t.references :particular, index: true, foreign_key: true
      t.references :sales_invoice, index: true, foreign_key: true
      t.integer :qty
      t.decimal :price
      t.decimal :amount

      t.timestamps
    end
  end
end
