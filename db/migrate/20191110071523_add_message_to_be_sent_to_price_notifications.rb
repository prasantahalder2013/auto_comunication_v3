class AddMessageToBeSentToPriceNotifications < ActiveRecord::Migration[5.2]
  def change
    add_column :price_notifications, :message_to_be_sent, :text
  end
end
