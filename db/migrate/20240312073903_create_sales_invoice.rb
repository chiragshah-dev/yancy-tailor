class CreateSalesInvoice < ActiveRecord::Migration[7.0]
  def change
    create_table :sales_invoices do |t|
      t.references :customer, index: true, foreign_key: true
      t.integer :invoice_number, autoincrement: true
      t.datetime :bill_date
      t.datetime :trial_date
      t.datetime :delievery_date
      t.decimal :advance_amount
      t.decimal :discount_amount
      t.decimal :total_amount
      t.decimal :due_amount

      t.timestamps
    end
  end
end
