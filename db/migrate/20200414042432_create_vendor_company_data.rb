class CreateVendorCompanyData < ActiveRecord::Migration[5.2]
  def change
    create_table :vendor_company_data do |t|
      t.string :company
      t.string :city
      t.string :country
      t.string :rating
      t.string :total_number_registered_users
      t.string :bidder_name
      t.string :bidder_status
      t.string :bidder_mobile
      t.string :bidder_email
      t.string :bidder_rating
      t.string :bidder_passcode
      t.string :bidder_first_registered_on
      t.string :bidder_last_viewed_on
      t.json :team_members
      t.text :team_members_text

      t.timestamps
    end
  end
end
