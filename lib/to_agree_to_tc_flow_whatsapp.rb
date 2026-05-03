class ToAgreeToTcFlowWhatsapp
  def self.perform
    puts "performing To Agree to T&C..Flow Sms job."
    users = User.where(otp_status: "success", active_status: "active", terms_conditions: "propose").where.not(rating: ["negative", "unknown"])

    users.each do |user|
      user_company = user.company
      company_type = user_company.try(:bussiness_type)
      count_threshold = 10000000
      dynamic_vars = [{ "type": "text", "text": user.name }]

      # fire notification after every 15 days
      if DateTime.now.strftime("%A").downcase == "tuesday"
        if company_type == "import" # for buyer
          WhatsappHelper.construct_conditional_whatsapp("ToAgreeToTcFlowWhatsapp", "Whatsapp", "buyer", user, company_type, count_threshold, dynamic_vars, nil, nil)
        elsif company_type == "export" # for vendor
          # # SmsHelper.construct_conditional_sms("ToAgreeToTcFlowSms", "SMS", "vendor", user, company_type, count_threshold, dynamic_vars)
        end
      end
    end
  end
end
