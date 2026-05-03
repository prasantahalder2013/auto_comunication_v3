class CreateAdvancePaymentPendings < ActiveRecord::Migration[5.2]
  def change
    create_table :advance_payment_pendings do |t|
      t.datetime :sales_date
      t.integer :number_of_days_since_sales_was_confirmed
      t.string :customer_name
      t.string :sales_contract_number
      t.string :material
      t.string :origin
      t.string :contract_quantity
      t.string :sales_price
      t.string :advance_to_pay
      t.string :advance_received
      t.string :balance_advance_amount

      t.timestamps
    end
  end
end
