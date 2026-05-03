class CreateFinalInvoicePaymentApprovalPendingDetailReports < ActiveRecord::Migration[5.2]
  def change
    create_table :final_invoice_payment_approval_pending_detail_reports do |t|
      t.string :sales_date
      t.integer :number_of_days_since_eta_has_passed
      t.string :company_name
      t.string :contract_number
      t.string :material
      t.string :sale_price
      t.string :loaded_net_quantity
      t.string :container_series
      t.string :container_number
      t.string :invoice_number
      t.string :final_invoice_amount
      t.string :advance_amount_recevied
      t.string :final_invoice_amount_received
      t.string :balance_final_invoice_amount

      t.timestamps
    end
  end
end
