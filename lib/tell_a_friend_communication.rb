class TellAFriendCommunication
  def self.perform
    TellAfriend.where(is_onboarded: false).each do |tell_a_friend|
      begin
        count_threshold = 10000000
        user = User.find_by(email: tell_a_friend.customer_email, rating: "positive")
        referrer = User.find(tell_a_friend.introducer_id)
        referrer_company = Company.find(tell_a_friend.introducer_company_id)
        company_type = referrer_company.try(:bussiness_type)
        referrer_name = referrer.name
        referrer_company_name = referrer_company.name
        payload = {"user_name" => user.name, "name" => tell_a_friend.customer_name, "referrer_name" => referrer_name, "referrer_company" => referrer_company_name}

        unless user
          if ((DateTime.now.cweek % 2) == 0) && (DateTime.now.strftime("%A").downcase == "tuesday")
            EmailHelper.construct_conditional_email_and_deliver_now("TellAFriendEmail", "Email", "buyer", tell_a_friend.customer_email, tell_a_friend.customer_name, "import", count_threshold, payload)
          end

          # if (DateTime.now.strftime("%A").downcase == "thursday")
          #   # SmsHelper.construct_conditional_sms_and_deliver_now("TellAFriendSms", "SMS", "buyer", tell_a_friend.customer_mobile_no, tell_a_friend.customer_name, "import", count_threshold, payload)
          # end
        end
      rescue Exception => e
        Rails.logger.info "Error: #{e}."
      end
    end


    TellAfriendVendor.where(is_onboarded: false).each do |tell_a_friend|
      begin
        count_threshold = 10000000
        user = User.find_by(email: tell_a_friend.customer_email, rating: "positive")
        referrer = User.find(tell_a_friend.introducer_id)
        referrer_company = Company.find(tell_a_friend.introducer_company_id)
        company_type = referrer_company.try(:bussiness_type)
        referrer_name = referrer.name
        referrer_company_name = referrer_company.name
        payload = {"user_name" => user.name, "name" => tell_a_friend.customer_name, "referrer_name" => referrer_name, "referrer_company" => referrer_company_name}

        unless user
          if ((DateTime.now.cweek % 2) == 0) && (DateTime.now.strftime("%A").downcase == "tuesday")
            EmailHelper.construct_conditional_email_and_deliver_now("TellAFriendEmail", "Email", "vendor", tell_a_friend.customer_email, tell_a_friend.customer_name, "export", count_threshold, payload)
          end

          # if (DateTime.now.strftime("%A").downcase == "thursday")
          #   # SmsHelper.construct_conditional_sms_and_deliver_now("TellAFriendSms", "SMS", "vendor", tell_a_friend.customer_mobile_no, tell_a_friend.customer_name, "export", count_threshold, payload)
          # end
        end
      rescue Exception => e
        Rails.logger.info "Error: #{e}."
      end
    end
  end
end
