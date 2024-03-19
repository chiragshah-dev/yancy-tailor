class Employee < ApplicationRecord
	enum maritial_status: [:married, :un_married]
	validates :mobile, presence: true, uniqueness: true
  validates :mobile, format: { with: /\A(\+\d{1,3})?\d{10}\z/, message: "should be a valid phone number" }
end