class CustomerNotViewedOffersNotificationSms

  def self.perform
    users = User.activated_bidder_buyers

    users.each do |user|
      dynamic_vars = {'user_name' => user.name}

      # If any logged-in user has not opened the app and viewed offers in last 15 days then this communication must be sent.
      # offer_viewed_in_last_15_days = user.buyer_offer_activity.where(viewed_offer: true).where(BuyerOfferActivity.arel_table[:viewed_offer_on].gt(Time.now-15.days))
      # unless (offer_viewed_in_last_15_days.size > 0)
      #   user_company = user.company
      #   if (user_company && ((DateTime.now.cweek % 2) == 0) && (DateTime.now.strftime("%A").downcase == "friday"))
      #     company_type = user_company.try(:bussiness_type)
      #     count_threshold = 10000000

      #     # SmsHelper.construct_conditional_sms("CustomerNotViewedOffersNotificationSms15Days", "SMS", "buyer", user, company_type, count_threshold)
      #   end
      # end

      # If any logged-in user has not opened the app and viewed offers in last 21 days then this communication must be sent.
      # offer_viewed_in_last_21_days = user.buyer_offer_activity.where(viewed_offer: true).where(BuyerOfferActivity.arel_table[:viewed_offer_on].gt(Time.now-21.days))
      # unless (offer_viewed_in_last_21_days.size > 0)
      #   user_company = user.company
      #   if (user_company && ((DateTime.now.cweek % 2) == 0) && (DateTime.now.strftime("%A").downcase == "tuesday"))
      #     company_type = user_company.try(:bussiness_type)
      #     count_threshold = 10000000

      #     # SmsHelper.construct_conditional_sms("CustomerNotViewedOffersNotificationSms21Days", "SMS", "buyer", user, company_type, count_threshold, dynamic_vars)
      #   end
      # end

      # If any logged-in user has not opened the app and viewed offers in last 21 days then this communication must be sent.
      offer_viewed_in_last_30_days = user.buyer_offer_activity.where(viewed_offer: true).where(BuyerOfferActivity.arel_table[:viewed_offer_on].gt(Time.now-30.days))
      unless (offer_viewed_in_last_30_days.size > 0)
        user_company = user.company
        if (user_company && ((DateTime.now.cweek % 3) == 0) && (DateTime.now.strftime("%A").downcase == "tuesday"))
          company_type = user_company.try(:bussiness_type)
          count_threshold = 10000000

          PushHelper.construct_conditional_push("CustomerNotViewedOffersNotificationPush30Days", "Push", "buyer", user, company_type, count_threshold, dynamic_vars)
        end
      end

    end
  end
end
