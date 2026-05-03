class BuyerNotViewedOffersNotificationEmail
  
  def self.perform
    users = User.buyers
    
    users.each do |user|
      notifications_setting = user.notifications_setting
      if notifications_setting.try(:not_viewing_offers_email)
        offer_viewed_in_last_17_days = user.buyer_offer_activity.where(viewed_offer: true).where(BuyerOfferActivity.arel_table[:viewed_offer_on].gt(Time.now-17.days))
      
        unless offer_viewed_in_last_17_days
          user_company = user.company
          company_type = user_company.try(:bussiness_type)
          mail_address_email = (Rails.env == "development") ? "haveji4@mewamundy.com" : user.email
          msg_email = "<p>You are being Missed at The Metalmann.  Offers of Your Required Material are available on the App.</p> <p> Please open the app to View Offers from across the World and Buy instantly From Your Trusted Face.</p>"
          email_subject = "Offers available for your required materials at The Metalmann"  
        
          NotificationEmail.deliver(user, mail_address_email, email_subject, msg_email, company_type, user.name)        
        end        
      end
    end
  end
  
end


