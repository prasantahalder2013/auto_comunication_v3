class TransactionWebinarComunication
  def self.perform
    puts "performing GenerateSalesContract Email,SMS,Push job."
    # Perople who ever have ever brought on the app it will go to them unless made them inactive.

    buyers = User.buyers_brought_on_the_app
    buyers.each do |user|
      user_company = user.company
      company_type = user_company.try(:bussiness_type)
      dynamic_vars = {"user_name" => user.name}

      if user_company
        count_threshold = 10000000

        # fire notification after every 15 days
        if company_type == "import" # for buyer
          if (user_company && (DateTime.now.strftime("%A").downcase == "saturday"))
            # SmsHelper.construct_conditional_sms("TransactionManagerWebinarSms", "SMS", "buyer", user, company_type, count_threshold, dynamic_vars)
          end

          if (user_company && (DateTime.now.strftime("%A").downcase == "saturday"))
            # SmsHelper.construct_conditional_sms("TransactionManagerWebinarPriorEventSms", "SMS", "buyer", user, company_type, count_threshold, dynamic_vars)
          end

          if (user_company && (["wednesday", "friday"].include?(DateTime.now.strftime("%A").downcase)))
            EmailHelper.construct_conditional_email("TransactionManagerWebinarEmail", "Email", "buyer", user, company_type, count_threshold, dynamic_vars)
          end
        end
      end

    end

  end
end
