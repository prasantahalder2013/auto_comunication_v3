class CreateAutoCommunicationContents < ActiveRecord::Migration[5.2]
  def change
    create_table :auto_communication_contents do |t|
      t.string :communication_identifier
      t.string :communication_type
      t.string :user_type
      t.text :communication_detail
      t.text :content

      t.timestamps
    end
  end
end
