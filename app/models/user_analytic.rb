class UserAnalytic < ApplicationRecord
  self.table_name = "user_analytic"
  
  belongs_to :user
end
