class ToCompleteRegistrationWhatsapp
  def self.perform
    puts "performing To Complete Registration Whatsapp job."
    users = User.where(active_status: "new", otp_status: "success").where.not(rating: ["negative", "unknown"])

    users.each do |user|
      user_company = user.company
      company_type = user_company.try(:bussiness_type)
      count_threshold = 10000000
      dynamic_vars = [{ "type": "text", "text": user.name }]

      # fire notification after every 15 days
      if (user_company && (DateTime.now.strftime("%A").downcase == "friday"))

        if company_type == "import" # for buyer
          WhatsappHelper.construct_conditional_whatsapp("ToCompleteRegistrationWhatsapp", "Whatsapp", "buyer", user, company_type, count_threshold, dynamic_vars, nil, nil)
        elsif company_type == "export" # for vendor
          # WhatsappHelper.construct_conditional_whatsapp("ToCompleteRegistrationWhatsapp", "Whatsapp", "vendor", user, company_type, count_threshold, dynamic_vars, nil, nil)
        end
      end
    end
  end
end
