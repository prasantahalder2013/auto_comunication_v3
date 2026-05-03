class AddUserNameToSentNotifications < ActiveRecord::Migration[5.2]
  def change
    add_column :sent_notifications, :user_name, :string
  end
end
