class SalesInvoiceItem < ApplicationRecord
  belongs_to :sales_invoice
  belongs_to :particular

  validate :unique_particular_per_invoice, on: :create

  private

  def unique_particular_per_invoice
    if SalesInvoiceItem.exists?(sales_invoice_id: sales_invoice_id, particular_id: particular_id)
      errors.add(:particular_id, "already added to this sales invoice")
    end
  end
end
