class CreateBusinessReadyBuyerCompanyReports < ActiveRecord::Migration[5.2]
  def change
    create_table :business_ready_buyer_company_report do |t|
      t.integer :company_id
      t.string :name
      t.string :city
      t.string :country
      t.string :bidder_name
    end
  end
end
