class BuyerBuyingCompanyDatum < ApplicationRecord
  def self.prepare_data
    BuyerBuyingCompanyDatum.delete_all
    
    users = User.activated_bidder_buyers
    users.each do |user|
      buyer_buying_company_data = BuyerBuyingCompanyDatum.new
      company = user.company
      country = Country.find(company.country_id)
      company_users = User.where(company_id: company.id)
      begin
        buyer_preferences_sub_categories = user.buyer_preferences_sub_categories
      rescue Exception => e
        buyer_preferences_sub_categories = []
      end      
      ports = user.buyer_ports.map {|bp| Port.find(bp.port_id).name}
      
      buyer_buying_company_data.buyer	= user.name
      buyer_buying_company_data.name_of_company	= company.name
      buyer_buying_company_data.billing_address	= company.billing_address
      buyer_buying_company_data.office_address	= company.office_address
      buyer_buying_company_data.city = company.city
      buyer_buying_company_data.country	= country.name
      buyer_buying_company_data.zip_code = company.zipcode
      buyer_buying_company_data.rating = company.raiting
      buyer_buying_company_data.description = company.description
      buyer_buying_company_data.additional_info	= company.additional_info
      buyer_buying_company_data.exposure_limit = nil
      buyer_buying_company_data.default_requirement_apprval	= company.default_bidding_approval
      buyer_buying_company_data.total_no_of_users	= company_users.size 
      buyer_buying_company_data.ports = ports.join(', ')
          
      
      buyer_buying_company_data.save
      
      h = {}
      buyer_preferences_sub_categories.each do |pref|
        puts "============================ #{pref}"
        p = pref.downcase.split(' ').join('_').gsub('-', '').gsub('/', '')
        puts "============================ #{p}"
        # eval("buyer_buying_company_data.#{p} = 'true'")
        h.merge!({"#{p}": true})
      end      
      
      buyer_buying_company_data.update(h)
      
    end
  end
  
  def self.prepare_buyer_company_data
    BuyerBuyingCompanyDatum.delete_all
    
    companies = Company.buyer_companies
    
    companies.each do |company|
      user = User.find_by(company_id: company.id, is_bidder: 1)
      buyer_buying_company_data = BuyerBuyingCompanyDatum.new
      country = Country.find(company.country_id)
      company_users = User.where(company_id: company.id)
      begin
        buyer_preferences_sub_categories = user.buyer_preferences_sub_categories
      rescue Exception => e
        buyer_preferences_sub_categories = []
      end      
      
      if user
        ports = user.buyer_ports.map {|bp| Port.find(bp.port_id).name}      
        buyer_buying_company_data.buyer	= user.name
      else
        ports = []
      end
            
      buyer_buying_company_data.name_of_company	= company.name
      buyer_buying_company_data.billing_address	= company.billing_address
      buyer_buying_company_data.office_address	= company.office_address
      buyer_buying_company_data.city = company.city
      buyer_buying_company_data.country	= country.name
      buyer_buying_company_data.zip_code = company.zipcode
      buyer_buying_company_data.rating = company.raiting
      buyer_buying_company_data.description = company.description
      buyer_buying_company_data.additional_info	= company.additional_info
      buyer_buying_company_data.exposure_limit = nil
      buyer_buying_company_data.default_requirement_apprval	= company.default_bidding_approval
      buyer_buying_company_data.total_no_of_users	= company_users.size 
      buyer_buying_company_data.ports = ports.join(', ')
          
      
      buyer_buying_company_data.save
      
      h = {}
      buyer_preferences_sub_categories.each do |pref|
        puts "============================ #{pref}"
        p = pref.downcase.split(' ').join('_').gsub('-', '').gsub('/', '')
        puts "============================ #{p}"
        # eval("buyer_buying_company_data.#{p} = 'true'")
        h.merge!({"#{p}": true})
      end      
      
      buyer_buying_company_data.update(h)      
      
    end
  end
  
  def self.prepare_vendor_company_data
    BuyerBuyingCompanyDatum.delete_all
    
    companies = Company.vendor_companies
    
    companies.each do |company|
      user = User.find_by(company_id: company.id, is_bidder: 1)
      buyer_buying_company_data = BuyerBuyingCompanyDatum.new
      country = Country.find(company.country_id)
      company_users = User.where(company_id: company.id)
      begin
        buyer_preferences_sub_categories = user.buyer_preferences_sub_categories
      rescue Exception => e
        buyer_preferences_sub_categories = []
      end      
      
      if user
        ports = user.buyer_ports.map {|bp| Port.find(bp.port_id).name}      
        buyer_buying_company_data.buyer	= user.name
      else
        ports = []
      end
            
      buyer_buying_company_data.name_of_company	= company.name
      buyer_buying_company_data.billing_address	= company.billing_address
      buyer_buying_company_data.office_address	= company.office_address
      buyer_buying_company_data.city = company.city
      buyer_buying_company_data.country	= country.name
      buyer_buying_company_data.zip_code = company.zipcode
      buyer_buying_company_data.rating = company.raiting
      buyer_buying_company_data.description = company.description
      buyer_buying_company_data.additional_info	= company.additional_info
      buyer_buying_company_data.exposure_limit = nil
      buyer_buying_company_data.default_requirement_apprval	= company.default_bidding_approval
      buyer_buying_company_data.total_no_of_users	= company_users.size 
      buyer_buying_company_data.ports = ports.join(', ')
          
      
      buyer_buying_company_data.save
      
      h = {}
      buyer_preferences_sub_categories.each do |pref|
        puts "============================ #{pref}"
        p = pref.downcase.split(' ').join('_').gsub('-', '').gsub('/', '')
        puts "============================ #{p}"
        # eval("buyer_buying_company_data.#{p} = 'true'")
        h.merge!({"#{p}": true})
      end      
      
      buyer_buying_company_data.update(h)      
      
    end
  end  
end
