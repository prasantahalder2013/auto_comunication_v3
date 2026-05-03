class BuyerOfferActivity < ApplicationRecord
  belongs_to :bid, foreign_key: :offer_id
end
