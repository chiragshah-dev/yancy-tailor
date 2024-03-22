class Company < ApplicationRecord
  has_one :user
  has_one_attached :logo

  # Regex
  VALID_PHONE_REGEX = /\A(\(\d{3}\) ?|\d{3}[-\.]?)?\d{3}[-\.]?\d{4}\z/

  # Validations
  validates :name, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :mobile, format:{with: VALID_PHONE_REGEX, multiline:true}
  validates :mobile, uniqueness: true, presence: true, numericality: true, length: { minimum: 10, maximum: 15 }

  # validates :logo, attached: true, content_type: ['image/png', 'image/jpg', 'image/jpeg'], dimension: { width: { min: 120, max: 120 }, height: { min: 180, max: 180 }, message: 'is not given between dimension(width: 120 and height: 180)' }
end
