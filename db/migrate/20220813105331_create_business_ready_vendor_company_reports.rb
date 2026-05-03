class CreateBusinessReadyVendorCompanyReports < ActiveRecord::Migration[6.1]
  def change
    create_table :business_ready_vendor_company_reports do |t|

      t.timestamps
    end
  end
end
