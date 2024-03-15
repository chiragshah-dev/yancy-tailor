class CreateCustomerPayment < ActiveRecord::Migration[7.0]
  def change
    create_table :customer_payments do |t|
      t.references :sales_invoice, index: true, foreign_key: true
      t.datetime :payment_date
      t.decimal :payment_amount
      t.integer :payment_mode
      t.string :cheque_number
      t.timestamps
    end
  end
end
