class AdvancePaymentPending < ApplicationRecord
  validates :sales_contract_number, uniqueness: true
end
