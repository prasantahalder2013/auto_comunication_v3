class AddSubjectToAutoCommunicationContents < ActiveRecord::Migration[5.2]
  def change
    add_column :auto_communication_contents, :subject, :text
  end
end
