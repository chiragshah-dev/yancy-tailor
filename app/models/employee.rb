class Employee < ApplicationRecord
	enum maritial_status: [:married, :un_married]
end