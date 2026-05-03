class Company < ApplicationRecord
  has_many :users_preferences
  has_many :buyer_ports
  has_many :vendor_countryports, foreign_key: 'seller_id'
  has_many :users
  has_many :vendor_kyc_docs
  has_many :vendor_banks
  has_many :transactions
  belongs_to :country
  
  def self.vendor_companies
    where(bussiness_type: 'export')
  end
  
  def self.buyer_companies
    where(bussiness_type: 'import')
  end
  
  def self.positive_buyer_companies
    where(bussiness_type: 'import', raiting: 'positive')
  end
  
  def self.kyc_approved_buyer_companies
    joins(:vendor_kyc_docs).where(companies: {bussiness_type: 'import'}, vendor_kyc_doc: {status: 'approved'}).distinct
  end
  
  def self.bank_details_approved_buyer_companies
    joins(:vendor_banks).where(companies: {bussiness_type: 'import'}, vendor_banks: {approve: true}).distinct
  end
  
  def self.business_ready_buyer_companies
    joins(:vendor_banks, :vendor_kyc_docs).where(companies: {bussiness_type: 'import'}, vendor_banks: {approve: true}, vendor_kyc_doc: {status: 'approved'}).distinct
  end
  
  def self.buyer_companies_who_have_bought_on_app
    joins(transactions: :sales_contract).where(companies: {raiting: 'positive'}).where.not(transactions: {step_completed: 0}, sales_contracts: {approve: '2'}).distinct
  end
end
