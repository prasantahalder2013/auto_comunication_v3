class ReportDataOfCompanyDetail
  def self.report_one
    ReportOfCompanyDetail.all.delete_all
    companies = Company.vendor_companies    
    activated_vendors = User.activated_vendors
    
    companies.each do |company|
      @user = nil
      country = Country.find(company.country_id)
      activated_vendors.each do |au|
        if au.company_id == company.id
          @user = au
        end
      end
      
      if @user
        ReportOfCompanyDetail.create(
          company_name: company.name,
          origin_country: country.name,
          port_names: @user ? @user.try(:vendor_port_names).join(', ') : nil,
          preferences: @user ? (@user.try(:vendor_preferences_all_sub_categories).map {|a| a.name}).join(', ') : nil
        )        
      end
    end
  end
  
  
  def self.report_two
    ReportOfCompanyDetail.all.delete_all
    companies = Company.buyer_companies  
    activated_buyers = User.activated_buyers  
    
    companies.each do |company|
      @user = nil
      country = Country.find(company.country_id)
      activated_buyers.each do |au|
        if au.company_id == company.id
          @user = au
        end
      end
      
      if @user
        ReportOfCompanyDetail.create(
          company_name: company.name,
          origin_country: country.name,
          port_names: @user ? @user.try(:buyer_port_names).join(', ') : nil,
          preferences: @user ? (@user.try(:users_preferences_all_sub_categories).map {|a| a.name}).join(', ') : nil
        )        
      end
    end
  end
  
end