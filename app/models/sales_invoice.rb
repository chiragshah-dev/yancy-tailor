class SalesInvoice < ApplicationRecord
	has_many :sales_invoice_items, dependent: :destroy
	accepts_nested_attributes_for :sales_invoice_items, allow_destroy: true
	belongs_to :customer
	has_many :customer_payments
end