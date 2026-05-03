class AddFieldsToPriceNotifications < ActiveRecord::Migration[5.2]
  def change
    add_column :price_notifications, :send_message_at, :datetime
    add_column :price_notifications, :send_message_at_ms, :string
  end
end
