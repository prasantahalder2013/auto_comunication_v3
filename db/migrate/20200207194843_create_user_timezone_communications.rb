class CreateUserTimezoneCommunications < ActiveRecord::Migration[5.2]
  def change
    create_table :user_timezone_communications do |t|
      t.string :communication_type
      t.string :name
      t.string :business_type
      t.integer :user_id
      t.text :subject
      t.text :message
      t.string :email
      t.string :phone
      t.string :device_type
      t.text :device_id
      t.text :device_token
      t.string :country
      t.string :country_code
      t.string :timezone
      t.boolean :sent, default: false
      t.datetime :sent_at

      t.timestamps
    end
  end
end
