class AddDynamicToAutoCommunicationContents < ActiveRecord::Migration[5.2]
  def change
    add_column :auto_communication_contents, :dynamic, :boolean, default: false
  end
end
