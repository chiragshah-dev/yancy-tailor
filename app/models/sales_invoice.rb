class SalesInvoice < ApplicationRecord
	has_many :sales_invoice_items, dependent: :destroy
	accepts_nested_attributes_for :sales_invoice_items, allow_destroy: true
	belongs_to :customer
	has_many :customer_payments
	enum status: [:pending, :in_progress, :completed] 


	validate :date_range_check

	def date_range_check
		if bill_date > delievery_date
			errors.add(:delievery_date, "should be greater than bill date")
		end
		unless trial_date >= bill_date && trial_date <= delievery_date
			errors.add(:trial_date, "should between bill date & delivery date")
		end
	end
end
