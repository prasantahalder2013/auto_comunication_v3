class CreateInvoiceContainers < ActiveRecord::Migration[6.1]
  def change
    create_table :invoice_containers do |t|

      t.timestamps
    end
  end
end
