class CreateBidBuyerRelations < ActiveRecord::Migration[5.2]
  def change
    create_table :bid_buyer_relations do |t|

      t.timestamps
    end
  end
end
