class CreateOfficeEverydayReports < ActiveRecord::Migration[5.2]
  def change
    create_table :office_everyday_reports do |t|
      t.datetime :report_date
      t.integer :no_of_buyer_visited
      t.integer :no_of_buyer_posted_requirement
      t.integer :no_of_buyer_brought_on_app
      t.integer :no_of_container_brought_on_app
      t.integer :total_quantity_brought_on_app
      t.integer :no_of_buyer_got_registered
      t.integer :no_of_buyer_available_in_the_app
      t.json :data_of_buyer_not_seen_app_last_two_months
      
      t.integer :no_of_vendor_visited
      t.integer :no_of_vendor_posted_offer
      t.integer :no_of_vendor_sold_on_app
      t.integer :no_of_container_sold_on_app
      t.integer :total_quantity_sold_on_app  
      t.integer :no_of_vendor_got_registered 
      t.integer :no_of_vendor_available_in_the_app   
      t.json :data_of_vendor_not_seen_app_last_two_months

      t.timestamps
    end
  end
end
