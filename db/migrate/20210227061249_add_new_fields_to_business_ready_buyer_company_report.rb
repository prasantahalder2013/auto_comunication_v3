
class AddNewFieldsToBusinessReadyBuyerCompanyReport < ActiveRecord::Migration[5.2]
  def change
    add_column :business_ready_buyer_company_report, :kyc_approved, :boolean, default: false
    add_column :business_ready_buyer_company_report, :bank_approved, :boolean, default: false
  end
end
