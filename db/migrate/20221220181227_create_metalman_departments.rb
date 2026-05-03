class CreateMetalmanDepartments < ActiveRecord::Migration[6.1]
  def change
    create_table :metalman_departments do |t|

      t.timestamps
    end
  end
end
