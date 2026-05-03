class CreateReportOfCompanyDetails < ActiveRecord::Migration[5.2]
  def change
    create_table :report_of_company_details do |t|
      t.string :company_name
      t.string :origin_country
      t.text :port_names
      t.text :preferences

      t.timestamps
    end
  end
end
