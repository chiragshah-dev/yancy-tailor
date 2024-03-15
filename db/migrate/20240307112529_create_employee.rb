class CreateEmployee < ActiveRecord::Migration[7.0]
  def change
    create_table :employees do |t|
      t.string :email
      t.string :name
      t.string :mobile
      t.string :address
      t.string :city
      t.string :state
      t.string :country
      t.datetime :dob
      t.integer :maritial_status, default: 0
      t.datetime :hiring_date
      t.string :home_phone
      t.timestamps null: false
    end
  end
end
