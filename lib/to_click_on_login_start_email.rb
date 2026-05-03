class ToClickOnLoginStartEmail
  def self.perform
    puts "performing To Click on Login-Start Email job."
    users = User.where(otp_status: "success", active_status: "active", terms_conditions: "agree", last_logged_in: nil).where.not(rating: ["negative", "unknown"])
    
    users.each do |user|
      user_company = user.company
      company_type = user_company.try(:bussiness_type)
      count_threshold = 10000000
      dynamic_vars = {"user_name" => user.name}
    
      # fire notification after every 15 days
      if (user_company && ((DateTime.now.cweek % 2) == 0) && (DateTime.now.strftime("%A").downcase == "tuesday"))
      
        if company_type == "import" # for buyer   
          EmailHelper.construct_conditional_email("ToClickOnLoginStartEmail", "Email", "buyer", user, company_type, count_threshold, dynamic_vars)
        elsif company_type == "export" # for vendor   
          EmailHelper.construct_conditional_email("ToClickOnLoginStartEmail", "Email", "vendor", user, company_type, count_threshold, dynamic_vars)  
        end        
              
      end        
    end       
  end  
end


