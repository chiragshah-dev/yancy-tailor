class CreateCustomer < ActiveRecord::Migration[7.0]
  def change
    create_table :customers do |t|
      t.string :name
      t.string :mobile
      t.string :address
      t.string :city
      t.string :state
      t.string :country
      t.string :alternative_mobile

      t.timestamps
    end
  end
end
