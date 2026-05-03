class AddAutoPriceNotificationToUsers < ActiveRecord::Migration[5.2]
  def change
    add_column :users, :offer_and_requirement_price_notification, :boolean, default: true
  end
end
