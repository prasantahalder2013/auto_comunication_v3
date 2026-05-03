class Bid < ApplicationRecord
  self.inheritance_column = nil
  
  has_many :bid_buyer_relations  
  belongs_to :preference, foreign_key: :prefference_id
  belongs_to :package
  has_many :bid_port_prices
  has_many :users_bids
  has_one :vw_mm_offer, class_name: "Vw::MmOffer", foreign_key: 'id'
  
  def port_ids
    bid_port_prices.map {|p| p.port_id}
  end
  
  # def preference_id
  #   preference_id
  # end
  
  def bid_users
    User.joins(company: [:users_preferences, :buyer_ports]).where(users_preferences: {preference_id: self.prefference_id}, buyer_ports: {port_id: self.port_ids}).distinct
  end  
end
