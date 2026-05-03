class CreateVendorUserEmails < ActiveRecord::Migration[6.1]
  def change
    create_table :vendor_user_emails do |t|

      t.timestamps
    end
  end
end
