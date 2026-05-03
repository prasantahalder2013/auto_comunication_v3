# DEPRICATED
class VendorNotViewedOffersNotificationSms
  
  def self.perform
    users = User.vendors
    
    users.each do |user|
      offer_posted_in_last_34_days = user.vendor_offer_activities.where(posted_offer: true).where(VendorOfferActivity.arel_table[:posted_offer_on].gt(Time.now-34.days))
    
      unless (offer_posted_in_last_34_days.size > 0)
        phone_sms = (Rails.env == "development") ? '919836157098' : (user.phone.gsub(/[^0-9]/, '') if user.phone)
        from_sms = 'METLMN'  
      
        msg_sms = "Dear #{user.name}, You are being Missed at MSC Metalmann. Requirements of #{user.vendor_preferences_sub_categories.join(',')} (subcategory) are available on the App. Please Click here to Post Offers and reach to Factories and Smelters across the World and Sell instantly To Your Trusted Face."
        NotificationSms.deliver(user, phone_sms, from_sms, msg_sms)    
      end
    
      # If vendor has not opened Requirement screen in App in last 7 days even once, then MMI must send on 8th day - In app Notification and on 11th day -  SME - reminding him to View Market Requirements so that he can know demand and price levels prevalent in different countries and Post an Offer accrodingly.
      requirement_viewed_in_last_11_days = user.vendor_requirement_activities.where(viewed_requirement: true).where(VendorRequirementActivity.arel_table[:viewed_requirement_on].gt(Time.now-11.days))

      unless (requirement_viewed_in_last_11_days.size > 0)
        phone_sms = (Rails.env == "development") ? '919836157098' : (user.phone.gsub(/[^0-9]/, '') if user.phone)
        from_sms = 'METLMN'

        msg_sms = "Dear #{user.name}, You can View Market Requirements of Materials from Factories and Smelters across the world at one place on the App. Please Click here to View Requirements and its Details  so that you can Post Offers for the same. Happy Business."
        NotificationSms.deliver(user, phone_sms, from_sms, msg_sms)    
      end

      # If vendor has not done any business means he has not sold anything in last 30 days, then we must send him 'In app Notification" on 30th day and SMS on 31st day and Email on 35th Day, suggesting that he msut view market requirements and its expected price and post offers to customers spread across world accordingly to explore business opportunities.  He must be with market always and not post offers just for sake of it.
      requirement_viewed_in_last_30_days = user.vendor_requirement_activities.where(viewed_requirement: true).where(VendorRequirementActivity.arel_table[:viewed_requirement_on].gt(Time.now-30.days))
      offer_posted_in_last_30_days = user.vendor_offer_activities.where(posted_offer: true).where(VendorOfferActivity.arel_table[:posted_offer_on].gt(Time.now-30.days))

      unless ((requirement_viewed_in_last_30_days.size > 0) || (offer_posted_in_last_30_days.size > 0))
        phone_sms = (Rails.env == "development") ? '919836157098' : (user.phone.gsub(/[^0-9]/, '') if user.phone)
        from_sms = 'METLMN'

        msg_sms = "Dear #{user.name}, Lot of business is happening with MSC Metalmann. You can View Requirements of all over the World and Post an Offer and in single click, transact business with Your Trusted Face."
        NotificationSms.deliver(user, phone_sms, from_sms, msg_sms)    
      end


      # If Vendor has not posted any offers in last 15 days, then we must ask him, by sending in app notification on 16th day, SMS on 18th day and Email on 21st day,  if there is any issue or is he facing any problem in Posting any Offers on the App. And send him details that how using Mail, he must reach us with his problem so as to resolve the same.
      offer_posted_in_last_17_days = user.vendor_offer_activities.where(posted_offer: true).where(VendorOfferActivity.arel_table[:posted_offer_on].gt(Time.now-17.days))
    
      unless (offer_posted_in_last_17_days.size > 0)
        phone_sms = (Rails.env == "development") ? '919836157098' : (user.phone.gsub(/[^0-9]/, '') if user.phone)
        from_sms = 'METLMN'  
      
        msg_sms = "Dear #{user.name}, No offers posted from your side recently. Requirements from across the world of Material you want to Sell are available on the App. Please Click here to Post Offers and Sell instantly To Your Trusted Face."
        NotificationSms.deliver(user, phone_sms, from_sms, msg_sms)    
      end 
    end
  end
  
end




