class Preference < ApplicationRecord
  has_many :users_preferences
  has_many :vendor_preferences
  has_one :lme_rate_simulation
end
