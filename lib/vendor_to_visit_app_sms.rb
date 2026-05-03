class VendorToVisitAppSms
  def self.perform
    puts "performing Post An Offer SMS job."
    users = User.where(otp_status: "success", active_status: "active", terms_conditions: "agree", token: nil).where.not(rating: ["negative", "unknown"])
    
    users.each do |user|
      notifications_setting = user.notifications_setting
      if notifications_setting.try(:to_visit_app_sms)
        user_company = user.company
        company_type = user_company.try(:bussiness_type)
        phone_sms = (Rails.env == "development") ? '919836157098' : (user.phone.gsub(/[^0-9]/, '') if user.phone)
        from_sms = 'METLMN' 
      
        days_difference = (Time.now.to_date - user.created.to_date).to_i if user.created

        if user.no_activity_in_last_five_days
          # fire notification after every 15 days
          if (days_difference && user_company && (days_difference % 6) == 0) && (days_difference >= 6)
          
            if company_type == "export" # for vendor   
              msg_sms = "Dear #{user.name}, You are being Missed at MSC Metalmann. You can View Requirements from all over the World and Post an Offer to Factories and Smelters across 78 countries in a single click and transact business with Your Trusted Face: MSC Metalmann."                                     
            end 
          
            # If mgs body available
            if msg_sms
              puts "Sent Notification to user: #{user.name}, #{phone_sms}"
                  
              # Send SMS
              NotificationSms.deliver(user, phone_sms, from_sms, msg_sms)    
            end
            # If mgs body available
          end
          # Checking days differences
        end
        # Check activity conditions        
      end
    end           
  end
end