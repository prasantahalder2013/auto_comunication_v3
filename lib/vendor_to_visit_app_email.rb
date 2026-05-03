class VendorToVisitAppEmail
  def self.perform
    puts "performing Vendor To Visit App Email job."
    users = User.where(otp_status: "success", active_status: "active", terms_conditions: "agree", token: nil).where.not(rating: ["negative", "unknown"])
    
    users.each do |user|
      notifications_setting = user.notifications_setting
      if notifications_setting.try(:to_visit_app_email)
        user_company = user.company
        company_type = user_company.try(:bussiness_type)
        mail_address_email = (Rails.env == "development") ? "haveji4@mewamundy.com" : user.email
      
        days_difference = (Time.now.to_date - user.created.to_date).to_i if user.created
      
        if user.no_activity_in_last_five_days
          # fire notification after every 20 days
          if (days_difference && user_company && (days_difference % 10) == 0) && (days_difference >= 10)
        
            if company_type == "export" # for vendor 
              msg_email = "<p>Dear #{user.name}, You are being Missed at MSC Metalmann.</p>  
              <p>You can View Requirements from all over the World and Post an Offer to Factories and Smelters across 78 countries in a single click and transact business with Your Trusted Face: MSC Metalmann.</p>  
              <p>Happy Business.</p>"  
              email_subject = "You are being Missed at MSC Metalmann"     
            end 
        
            puts "Sent Notification to user: #{user.name}, #{mail_address_email}" 
                
            # Send Email  
            if mail_address_email
              NotificationEmail.deliver(user, mail_address_email, email_subject, msg_email, company_type, user.name)       
            end        
          end        
        end        
      end
    end 
                  
  end  
end
