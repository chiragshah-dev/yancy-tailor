class CreateCustomerParticulars < ActiveRecord::Migration[7.0]
  def change
    create_table :customer_particulars do |t|
      t.references :customer, index: true, foreign_key: true
      t.references :particular, index: true
      t.text :particular_detail

      t.timestamps
    end
  end
end
