class AddNotificationTimeToAutoCommunicationContents < ActiveRecord::Migration[5.2]
  def change
    add_column :auto_communication_contents, :notification_time, :integer
    add_column :auto_communication_contents, :send_with_other, :boolean, default: false
  end
end
