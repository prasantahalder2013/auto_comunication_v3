class FeatureWebinarComunication
  def self.perform
    puts "performing To Click on Login-Start Email job."
    users = User.buyers.where(otp_status: "success", active_status: "active", terms_conditions: "agree", rating: "positive").where.not(last_logged_in: nil)

    users.each do |user|
      unless user.users_bids.size > 0
        user_company = user.company
        company_type = user_company.try(:bussiness_type)
        count_threshold = 10000000
        dynamic_vars = {'user_name' => user.name}

        # fire notification after every 15 days
        if company_type == "import" # for buyer
          if (user_company && (DateTime.now.strftime("%A").downcase == "friday"))
            # SmsHelper.construct_conditional_sms("FeaturesWebinarSms", "SMS", "buyer", user, company_type, count_threshold, dynamic_vars)
          end

          if (user_company && (DateTime.now.strftime("%A").downcase == "friday"))
            # SmsHelper.construct_conditional_sms("FeaturesWebinarPriorEventSms", "SMS", "buyer", user, company_type, count_threshold, dynamic_vars)
          end

          if (user_company && (["thursday", "tuesday"].include?(DateTime.now.strftime("%A").downcase)))
            EmailHelper.construct_conditional_email("FeaturesWebinarEmail", "Email", "buyer", user, company_type, count_threshold, dynamic_vars)
          end
        end
      end
    end
  end
end
