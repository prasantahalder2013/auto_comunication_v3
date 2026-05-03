class UsersBid < ApplicationRecord
  has_one :bid_transaction, class_name: "Transaction", foreign_key: "users_bid_id"
end
