class AddFieldsToAutoCommunicationContents < ActiveRecord::Migration[5.2]
  def change
    add_column :auto_communication_contents, :required_user_action, :text
    add_column :auto_communication_contents, :communication_info, :text
    add_column :auto_communication_contents, :frequency, :text
    add_column :auto_communication_contents, :stop_condition, :text
    add_column :auto_communication_contents, :restart_condition, :text
    add_column :auto_communication_contents, :bidder, :boolean, default: false
    add_column :auto_communication_contents, :team, :boolean, default: false
  end
end
