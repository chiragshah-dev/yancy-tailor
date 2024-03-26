class SalesInvoiceItem < ApplicationRecord
  belongs_to :sales_invoice
  belongs_to :particular

end
