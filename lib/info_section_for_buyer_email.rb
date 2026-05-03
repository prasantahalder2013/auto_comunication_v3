class InfoSectionForBuyerEmail
  def self.perform 
    if Date.today.day == 22
      users = User.buyers
      
      users.each do |user|
        notifications_setting = user.notifications_setting
        if notifications_setting.try(:how_to_use_info_section_email)
          mail_address_email = (Rails.env == "development") ? "haveji4@mewamundy.com" : user.email
        
          msg_email = "<p>You can learn Salient Featuers of App, can know How to Use the same explained in illustrative videos and know much more about Metal Market around the World - all at one place and a single click away  - Info Section on the App.</p>  
  <p>Happy Exploring</p>"
        
          email_subject = "Metal Market Buzz, How To Do Videos, Salient Features of The Metalmann and much more - available in Info Section"
        
          NotificationEmail.deliver(user, mail_address_email, email_subject, msg_email, company_type, user.name)           
        end        
      end
      
    end
  end
end
