class CustomerPayment < ApplicationRecord
	belongs_to :sales_invoice
	enum payment_mode: [:by_cash, :by_cheque]
end