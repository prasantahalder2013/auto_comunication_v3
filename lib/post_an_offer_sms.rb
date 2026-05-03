class PostAnOfferSms
  def self.perform
    puts "performing Post An Offer SMS job."
    users = User.activated_vendors

    users.each do |user|
      user_company = user.company
      company_type = user_company.try(:bussiness_type)
      dynamic_vars = {'user_name' => user.name}

      if user.not_posted_offer_in_last_thirty_days
        # fire notification after every 20 days
        if (user_company && ((DateTime.now.cweek % 2) == 0) && (DateTime.now.strftime("%A").downcase == "thursday"))
          count_threshold = 10000000

          # # SmsHelper.construct_conditional_sms("PostAnOfferSms", "SMS", "vendor", user, company_type, count_threshold)
          PushHelper.construct_conditional_push("PostAnOfferPush", "Push", "vendor", user, company_type, count_threshold, dynamic_vars)
        end
      end
    end
  end

end
