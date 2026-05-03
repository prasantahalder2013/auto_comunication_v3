class CreateCourierDetailsPendingDetailsReports < ActiveRecord::Migration[5.2]
  def change
    create_table :courier_details_pending_details_reports do |t|
      t.string :sales_date
      t.integer :number_of_days_since_original_bl_uploaded
      t.string :company_name
      t.string :contract_number
      t.string :invoice_number
      t.string :material
      t.string :origin_name
      t.string :container_series
      t.string :loaded_net_quantity
      t.string :container_number
      t.string :eta
      t.string :sale_price
      t.string :destination_port_name
      t.string :vendor_name
      t.string :vendor_country

      t.timestamps
    end
  end
end
