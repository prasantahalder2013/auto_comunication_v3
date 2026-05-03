class InvitationToDownloadAppWhatsapp
  def self.perform
    puts "performing Invitation to Download App Whatsapp job."
    users = User.where(invitation_status: nil, otp_status: nil, otp_response: nil).where.not(rating: ["negative", "unknown"])
    # users = User.joins(:company).where(users: {rating: "positive", otp_status: nil, otp_response: nil}, companies: {raiting: "positive"})


    users.each do |user|
      user_company = user.company
      company_type = user_company.try(:bussiness_type)
      count_threshold = 10000000
      dynamic_vars = [{ "type": "text", "text": user.name }]

      if company_type == "import" # for buyer
        WhatsappHelper.construct_conditional_whatsapp("InvitationToDownloadAppWhatsapp", "Whatsapp", "buyer", user, company_type, count_threshold, dynamic_vars, nil, nil)
      elsif company_type == "export" # for vendor
        # WhatsappHelper.construct_conditional_whatsapp("InvitationToDownloadAppWhatsapp", "Whatsapp", "vendor", user, company_type, count_threshold, dynamic_vars, nil, nil)
      end

      user.update(invitation_status: "pending")
    end
  end
end
