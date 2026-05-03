class Transaction < ApplicationRecord
  has_many :payments
  belongs_to :company
  has_one :sales_contract
  
  # def self.buyer_companies_who_have_bought_on_app
  #   joins(:company).where.not(transactions: {step_completed: 0}).where(companies: {rating: 'positive'}).distinct.group('company_id')
  # end
end
