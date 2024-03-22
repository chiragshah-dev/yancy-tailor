class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  validates :phone, uniqueness: true
  belongs_to :company
  validates :phone, format: { with: /\A(\+\d{1,3})?\d{10}\z/, message: "should be a valid phone number" }
  has_one_attached :profile_image
	enum maritial_status: [:married, :un_married]

  def email_required?
  false
  end
  
  def email_changed?
  false
  end

end
