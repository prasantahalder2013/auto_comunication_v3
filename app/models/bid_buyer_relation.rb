class BidBuyerRelation < ApplicationRecord
  self.table_name = "bid_buyer_relation"
  
  belongs_to :user, foreign_key: :bidder_id
end
