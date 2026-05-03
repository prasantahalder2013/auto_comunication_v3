class PostAnOfferEmail
  
  def self.perform
    puts "performing Post An Offer Email job."
    users = User.activated_vendors
    
    users.each do |user|
      user_company = user.company
      company_type = user_company.try(:bussiness_type)
      dynamic_vars = {'user_name' => user.name}
    
      if user.not_posted_offer_in_last_thirty_days
        # fire notification after every 20 days
        if (user_company && (Date.today.month_week == 4) && (DateTime.now.strftime("%A").downcase == "tuesday"))
          count_threshold = 10000000    
          
          EmailHelper.construct_conditional_email("PostAnOfferEmail", "Email", "vendor", user, company_type, count_threshold, dynamic_vars)              
        end        
      end  
    end               
  end
  
end