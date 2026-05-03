class CreateUserEmails < ActiveRecord::Migration[6.1]
  def change
    create_table :user_emails do |t|

      t.timestamps
    end
  end
end
