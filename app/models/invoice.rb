class Invoice < ApplicationRecord
  has_many :invoice_containers
end
