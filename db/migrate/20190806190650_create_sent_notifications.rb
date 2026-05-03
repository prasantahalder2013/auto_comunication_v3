class CreateSentNotifications < ActiveRecord::Migration[5.2]
  def change
    create_table :sent_notifications do |t|
      t.integer :user_id
      t.string :communication_channel
      t.string :sent_notification_type
      t.string :sent_notification_subject
      t.string :sent_notification_content
      t.date :sent_at

      t.timestamps
    end
  end
end
