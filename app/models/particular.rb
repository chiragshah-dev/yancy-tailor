class Particular < ApplicationRecord
  serialize :measurement, Array
  has_many :customer_particulars
  has_many :customers, through: :customer_particulars
  has_many :sales_invoice_items
end