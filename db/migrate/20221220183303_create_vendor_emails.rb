class CreateVendorEmails < ActiveRecord::Migration[6.1]
  def change
    create_table :vendor_emails do |t|

      t.timestamps
    end
  end
end
