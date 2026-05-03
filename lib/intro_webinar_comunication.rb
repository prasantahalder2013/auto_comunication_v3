class IntroWebinarComunication
  def self.perform
    users = User.buyers.joins(:company).where(users: {rating: "positive", otp_status: nil, last_logged_in: nil}, companies: {raiting: "positive"})

    users.each do |user|
      dynamic_vars = {'user_name' => user.name}
      user_company = user.company
      company_type = user_company.try(:bussiness_type)
      count_threshold = 1000

      if company_type == "import" # for buyer
        if (user_company && (DateTime.now.strftime("%A").downcase == "thursday"))
          # SmsHelper.construct_conditional_sms("IntroWebinarSms", "SMS", "buyer", user, company_type, count_threshold, dynamic_vars)
        end

        if (user_company && (DateTime.now.strftime("%A").downcase == "thursday"))
          # SmsHelper.construct_conditional_sms("IntroWebinarPriorEventSms", "SMS", "buyer", user, company_type, count_threshold, dynamic_vars)
        end

        if (user_company && (["wednesday", "monday"].include?(DateTime.now.strftime("%A").downcase)))
          EmailHelper.construct_conditional_email("IntroWebinarEmail", "Email", "buyer", user, company_type, count_threshold, dynamic_vars)
        end
      end
    end
  end
end
