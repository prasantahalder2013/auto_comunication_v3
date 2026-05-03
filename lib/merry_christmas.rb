class MerryChristmas
  def self.populate
    @vendors = User.vendors
    @vendors.each do |user|
      user_company = user.company
      company_type = user_company.try(:bussiness_type) 
      dynamic_vars = {'user_name' => user.name}
      
      if (user_company && (DateTime.now.strftime("%B").downcase == "december") && (DateTime.now.strftime("%d") == "25"))
        count_threshold = 10000000    
        
        EmailHelper.construct_conditional_email("MerryChristmasEmail", "Email", "vendor", user, company_type, count_threshold, dynamic_vars)        
      end        
    end

    @buyers = User.buyers
    @buyers.each do |user|
      user_company = user.company
      company_type = user_company.try(:bussiness_type) 
      
      if (user_company && (DateTime.now.strftime("%B").downcase == "december") && (DateTime.now.strftime("%d") == "25"))
        count_threshold = 10000000    
        
        EmailHelper.construct_conditional_email("MerryChristmasEmail", "Email", "buyer", user, company_type, count_threshold, dynamic_vars)        
      end       
    end
  end
end

