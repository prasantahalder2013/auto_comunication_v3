class CreateCommunicationSendConditionAndCounts < ActiveRecord::Migration[5.2]
  def change
    create_table :communication_send_condition_and_counts do |t|
      t.string :communication_identifier
      t.string :communication_type
      t.string :user_type
      t.integer :user_id
      t.integer :message_sent_count, default: 0
      t.boolean :limit_reached, default: false

      t.timestamps
    end
  end
end
