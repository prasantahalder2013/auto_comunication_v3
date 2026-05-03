class AddNotificationTimeToUserTimezoneCommunications < ActiveRecord::Migration[5.2]
  def change
    add_column :user_timezone_communications, :notification_time, :integer
    add_column :user_timezone_communications, :send_with_other, :boolean, default: false
  end
end
