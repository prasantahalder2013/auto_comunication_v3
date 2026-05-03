class CreateAutoCommunicationErrors < ActiveRecord::Migration[5.2]
  def change
    create_table :auto_communication_errors do |t|
      t.text :exception_details
      t.string :module

      t.timestamps
    end
  end
end
