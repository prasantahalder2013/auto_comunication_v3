class CreatePriceNotifications < ActiveRecord::Migration[5.2]
  def change
    create_table :price_notifications do |t|
      t.integer :user_id
      t.string :name
      t.string :phone
      t.string :email
      t.json :market_rates
      t.json :offers_available
      t.text :msg_text_1
      t.string :country_code
      t.string :country
      t.string :timezone
      t.integer :country_code_number
      t.string :currency_name
      t.string :currency_code

      t.timestamps
    end
  end
end
