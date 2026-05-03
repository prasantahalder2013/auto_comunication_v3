class CreateVendorOfferActivities < ActiveRecord::Migration[5.2]
  def change
    create_table :vendor_offer_activities do |t|
      t.integer :user_id
      t.integer :offer_id
      t.string :offer_type
      t.boolean :posted_offer, default: false
      t.datetime :posted_offer_on
      t.boolean :created_draft_offer, default: false
      t.datetime :created_draft_offer_on

      t.timestamps      
    end
  end
end
