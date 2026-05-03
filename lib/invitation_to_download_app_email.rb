class InvitationToDownloadAppEmail
  
  def self.perform
    puts "performing Invitation to Download App Email job."
    users = User.joins(:company).where(users: {rating: "positive", otp_status: nil, otp_response: nil}, companies: {raiting: "positive"})
    
    users.each do |user|
      dynamic_vars = {'user_name' => user.name}
      user_company = user.company
      company_type = user_company.try(:bussiness_type)
      count_threshold = 10000000
    
      # fire notification after every 15 days
      if (user_company && ((DateTime.now.cweek % 2) == 0) && (DateTime.now.strftime("%A").downcase == "thursday"))
        if company_type == "import" # for buyer
          EmailHelper.construct_conditional_email("InvitationToDownloadAppEmail", "Email", "buyer", user, company_type, count_threshold, dynamic_vars)
        elsif company_type == "export" # for vendor  
          EmailHelper.construct_conditional_email("InvitationToDownloadAppEmail", "Email", "vendor", user, company_type, count_threshold, dynamic_vars)
        end         
      end      
    end    
  end
  
end