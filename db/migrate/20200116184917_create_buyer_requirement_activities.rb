class CreateBuyerRequirementActivities < ActiveRecord::Migration[5.2]
  def change
    create_table :buyer_requirement_activities do |t|
      t.integer :user_id
      t.integer :requirement_id
      t.string :requirement_type
      t.boolean :requirement_posted, default: true
      t.datetime :requirement_posted_on

      t.timestamps
    end
  end
end
