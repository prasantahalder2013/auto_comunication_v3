class HowToUseChatForVendorEmail
  def self.perform        
    if Date.today.day == 16
      users = User.vendors
      
      users.each do |user|
        notifications_setting = user.notifications_setting
        if notifications_setting.try(:how_to_use_chat_email)
          mail_address_email = (Rails.env == "development") ? "haveji4@mewamundy.com" : user.email
        
          msg_email = "<p>Using Chat option, you can always reach out to Customers and ask more details about requirements, negotitate prices and post an offer to finalise business across the globle in a single click.</p>"
        
          email_subject = "Chat directly with Customers across the globe"
        
          NotificationEmail.deliver(user, mail_address_email, email_subject, msg_email, company_type, user.name)  
        end
      end
    end
  end
end


