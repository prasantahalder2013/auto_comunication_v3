class Package < ApplicationRecord
  belongs_to :user, foreign_key: :seller_id
  has_one :product
  belongs_to :origin
end
