class CreateVendorRequirementActivities < ActiveRecord::Migration[5.2]
  def change
    create_table :vendor_requirement_activities do |t|
      t.integer :user_id
      t.integer :requirement_id
      t.string :requirement_type
      t.boolean :viewed_requirement, default: false
      t.datetime :viewed_requirement_on
            
      t.timestamps      
    end
  end
end
