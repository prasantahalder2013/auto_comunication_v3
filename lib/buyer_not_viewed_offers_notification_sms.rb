class BuyerNotViewedOffersNotificationSms
  
  def self.perform
    users = User.buyers
    
    users.each do |user|
      notifications_setting = user.notifications_setting
      if notifications_setting.try(:not_viewing_offers_sms)
        offer_viewed_in_last_11_days = user.buyer_offer_activity.where(viewed_offer: true).where(BuyerOfferActivity.arel_table[:viewed_offer_on].gt(Time.now-11.days))
      
        unless offer_viewed_in_last_11_days
          phone_sms = (Rails.env == "development") ? '919836157098' : (user.phone.gsub(/[^0-9]/, '') if user.phone)
          from_sms = 'METLMN'  
        
          msg_sms = "Dear #{user.name}, You are being Missed at The Metalmann.  Offers of Your Required Material are available on the App. Please open the app to View Offers from across the World and Buy instantly From Your Trusted Face."
          NotificationSms.deliver(user, phone_sms, from_sms, msg_sms)      
        end
      
        # If user has viewd offers in last 15 days, but has not 1)did not buy any fixed price offer 2) did not place any bid for range and open offers, then on 16th day we must send him "In app Notification and on 21st day, SMS" explaning in brief, that he can 
        offer_viewed_in_last_20_days = user.buyer_offer_activity.where(brought_offer: true).where(BuyerOfferActivity.arel_table[:brought_offer_on].gt(Time.now-20.days)).or(user.buyer_offer_activity.where(placed_bid_to_offer: true).where(BuyerOfferActivity.arel_table[:placed_bid_to_offer_on].gt(Time.now-20.days)))
      
        unless offer_viewed_in_last_20_days
          phone_sms = (Rails.env == "development") ? '919836157098' : (user.phone.gsub(/[^0-9]/, '') if user.phone)
          from_sms = 'METLMN'  
        
          msg_sms = "Know More Details of Offers available by using CHAT option given in Offer Details Page. You can  Buy Instantly in all Fixed Price Offers and Can Put Your Bid for Range & Open Price Offers & Negotiate using CHAT option."
          NotificationSms.deliver(user, phone_sms, from_sms, msg_sms)            
        end
      
      
        # If user has viewd offers in last 20 days, but has not 1)did not buy any fixed price offer 2) did not place any bid for range and open offers, then on 21st day, we must send him "In app Notification" and on 26th day "SMS" explaning in brief, that he can Post a Requirement for his sub-category, if he is not finding offers for his preferred origin or his expected price. 
        offer_viewed_in_last_25_days = user.buyer_offer_activity.where(brought_offer: true).where(BuyerOfferActivity.arel_table[:brought_offer_on].gt(Time.now-25.days)).or(user.buyer_offer_activity.where(placed_bid_to_offer: true).where(BuyerOfferActivity.arel_table[:placed_bid_to_offer_on].gt(Time.now-25.days))).or(user.buyer_offer_activity.where(viewed_offer: true).where(BuyerOfferActivity.arel_table[:viewed_offer_on].gt(Time.now-25.days)))
      
        unless offer_viewed_in_last_25_days
          phone_sms = (Rails.env == "development") ? '919836157098' : (user.phone.gsub(/[^0-9]/, '') if user.phone)
          from_sms = 'METLMN'  
        
          msg_sms = "Not finding your required material at your expecged price or from your prefrred origin, you can always Post a Requirement and ask for Offers from across the world."
          NotificationSms.deliver(user, phone_sms, from_sms, msg_sms)            
        end
      
      
        # If user is viewing the app, any section,  but has not posted any requirement for his any of sub-category in last 20 days, then on 21st day, we must send him "In app Notification and on 26th day, 'SMS" explaining him "Post a Requirement" feature of the app and prompt him that he can reach to all vendors with his requirement and with his expected base price. 
        requirement_posted_in_last_25_days = user.buyer_requirement_activity.where(requirement_posted: true).where(BuyerRequirementActivity.arel_table[:requirement_posted_on].gt(Time.now-25.days))
      
        unless requirement_posted_in_last_25_days
          phone_sms = (Rails.env == "development") ? '919836157098' : (user.phone.gsub(/[^0-9]/, '') if user.phone)
          from_sms = 'METLMN'  
        
          msg_sms = "You can always ask for Offers of #{user.buyer_preferences_sub_categories.join(',')} (sub category) from Across 78 Countries for Your Required Material from Your Preferred Origin at Your Expected Price, in a single click by using our very innovative feature - Post A Requirement."
          NotificationSms.deliver(user, phone_sms, from_sms, msg_sms)             
        end        
      end
    end
  end
  
end




