class CreateEtaReports < ActiveRecord::Migration[5.2]
  def change
    create_table :eta_reports do |t|
      t.string :sales_date      
      t.string :eta_date      
      t.string :last_updated      
      t.string :company_name      
      t.string :contract_number      
      t.string :material      
      t.string :origin_name      
      t.string :container_series      
      t.string :loaded_net_quantity      
      t.string :container_number      
      t.string :sale_price      
      t.string :destination_port_name      
      t.string :vendor_name      
      t.string :vendor_country      
      t.string :link_to_update_eta
      

      t.timestamps
    end
  end
end
