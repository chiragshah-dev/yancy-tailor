class Customer < ApplicationRecord
  has_many :customer_particulars, dependent: :destroy
  has_many :particulars, through: :customer_particulars
  accepts_nested_attributes_for :customer_particulars, allow_destroy: true

  has_many :sales_invoices
  validates :mobile, presence: true, uniqueness: true
  validates :mobile, format: { with: /\A(\+\d{1,3})?\d{10}\z/, message: "should be a valid phone number" }

end