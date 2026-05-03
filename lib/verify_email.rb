class VerifyEmail
  
  def self.perform
    puts "performing VerifyEmail Email job."
    users = User.joins(:company).where(users: {rating: "positive", otp_status: "success", email_varified: false}, companies: {raiting: "positive"})
    
    users.each do |user|
      encoded_email = Base64.encode64(user.email)

      dynamic_vars = {'user_name' => user.name, 'email' => user.email, 'verification_token' => encoded_email}
      user_company = user.company
      company_type = user_company.try(:bussiness_type)
      count_threshold = 10000000
    
      # fire notification after every 15 days
      if (user_company && (DateTime.now.strftime("%A").downcase == "monday"))
        if company_type == "import" # for buyer
          EmailHelper.construct_conditional_email("VerifyEmail", "Email", "buyer", user, company_type, count_threshold, dynamic_vars)
        elsif company_type == "export" # for vendor  
          EmailHelper.construct_conditional_email("VerifyEmail", "Email", "vendor", user, company_type, count_threshold, dynamic_vars)
        end         
      end      
    end    
  end
  
end