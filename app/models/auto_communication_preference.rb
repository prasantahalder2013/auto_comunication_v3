class AutoCommunicationPreference < ApplicationRecord
  validates :communication_identifier, :uniqueness => {:scope => :user_id}
end
