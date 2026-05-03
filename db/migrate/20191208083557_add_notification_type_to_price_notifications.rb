class AddNotificationTypeToPriceNotifications < ActiveRecord::Migration[5.2]
  def change
    add_column :price_notifications, :notification_type, :string
  end
end
