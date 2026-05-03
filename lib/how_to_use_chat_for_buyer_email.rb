class HowToUseChatForBuyerEmail
  def self.perform        
    if Date.today.day == 16
      users = User.buyers
      
      users.each do |user|
        notifications_setting = user.notifications_setting
        if notifications_setting.try(:how_to_use_chat_email)
          mail_address_email = (Rails.env == "development") ? "haveji4@mewamundy.com" : user.email
        
          msg_email = "<p>Using Chat option, you can always reach out to yards and ask more details about offer, negotitate prices and finalise business across the globle in a single click.</p>  
  <p>The Metalmann truly empowers you to reach out and explore the whole world of non ferrous metals and metal scraps.</p>"
        
          email_subject = "Chat directly with Scrap Yards across the globe"
                
          NotificationEmail.deliver(user, mail_address_email, email_subject, msg_email, company_type, user.name)            
        end        
      end
    end
  end
end


