class InvitationToDownloadAppSms
  def self.perform
    puts "performing Invitation to Download App SMS job."
    users = User.joins(:company).where(users: {rating: "positive", otp_status: nil, otp_response: nil}, companies: {raiting: "positive"})

    # users.each do |user|
    #   dynamic_vars = {'user_name' => user.name}
    #   user_company = user.company
    #   company_type = user_company.try(:bussiness_type)
    #   count_threshold = 10000000

    #   if (user_company && (DateTime.now.strftime("%A").downcase == "monday"))
    #     if company_type == "import" # for buyer
    #       # SmsHelper.construct_conditional_sms("InvitationToDownloadAppSms", "SMS", "buyer", user, company_type, count_threshold, dynamic_vars)
    #     elsif company_type == "export" # for vendor
    #       # SmsHelper.construct_conditional_sms("InvitationToDownloadAppSms", "SMS", "vendor", user, company_type, count_threshold, dynamic_vars)
    #     end
    #   end
    # end
  end

end
