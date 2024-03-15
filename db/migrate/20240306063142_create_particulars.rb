class CreateParticulars < ActiveRecord::Migration[7.0]
  def change
    create_table :particulars do |t|
      t.string :name
      t.text :measurement

      t.timestamps
    end
  end
end
