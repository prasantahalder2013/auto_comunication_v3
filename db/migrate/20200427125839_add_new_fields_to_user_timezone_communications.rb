class AddNewFieldsToUserTimezoneCommunications < ActiveRecord::Migration[5.2]
  def change
    add_column :user_timezone_communications, :new_email_layout, :boolean, default: false
  end
end
