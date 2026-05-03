# DEPRICATED
class VendorDraftOffersNotificationEmail
  
  def self.perform
    users = User.vendors
    
    users.each do |user|
      notifications_setting = user.notifications_setting
      if notifications_setting.try(:not_viewed_offers_notification_email)
     
        # If vendor has not created and saved any offer as Draft offer in last 30 days, then on 31st  day, we must send in app notification and Email explaning how he can prepare and save offers as Draft Offers without posting it to market and later he can publish the same. This will save his time and increase his efficiency. Further Team can always, make draft offers and Bidder can see the same and Post, after changing, if he wish to. 
        offer_drafted_in_last_30_days = user.vendor_offer_activities.where(created_draft_offer: true).where(VendorOfferActivity.arel_table[:created_draft_offer_on].gt(Time.now-30.days))
    
        unless (offer_drafted_in_last_30_days.size > 0)
          user_company = user.company
          company_type = user_company.try(:bussiness_type)
          mail_address_email = (Rails.env == "development") ? "haveji4@mewamundy.com" : user.email
          msg_email = "<p>Dear #{user.name},</p> <p>Draft offers can always be made and saved as per your convenience and can be posted later to reach market quickly.</p>"
          email_subject = "Save Draft Offers to be Posted later"  

          NotificationEmail.deliver(user, mail_address_email, email_subject, msg_email, company_type, user.name) 
        end          
      end
    end
  end  
end





