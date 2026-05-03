class CreateAutoCommunicationPreferences < ActiveRecord::Migration[5.2]
  def change
    create_table :auto_communication_preferences do |t|
      t.integer :user_id
      t.boolean :active, default: true
      t.string :communication_identifier
      t.string :communication_type
      t.string :user_type

      t.timestamps
    end
  end
end
