class CustomerParticular < ApplicationRecord
  belongs_to :customer
  belongs_to :particular
  serialize :particular_detail, Hash
end