class AddLastSentOnToPriceNotifications < ActiveRecord::Migration[5.2]
  def change
    add_column :price_notifications, :last_sent_on, :date
  end
end
