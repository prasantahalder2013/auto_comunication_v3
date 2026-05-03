class CreateBuyerOfferActivities < ActiveRecord::Migration[5.2]
  def change
    create_table :buyer_offer_activities do |t|
      t.integer :user_id
      t.integer :offer_id
      t.string :offer_type
      t.boolean :viewed_offer, default: false
      t.datetime :viewed_offer_on
      t.boolean :brought_offer, default: false
      t.datetime :brought_offer_on
      t.boolean :placed_bid_to_offer, default: false
      t.datetime :placed_bid_to_offer_on

      t.timestamps
    end
  end
end
