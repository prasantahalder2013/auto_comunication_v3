class ReminderInvitationToDownloadAppSms
  def self.perform
    puts "performing Reminder Invitation to Download App SMS job."
    users = User.where(rating: "positive", otp_status: nil, otp_response: nil)

    users.each do |user|
      user_company = user.company
      company_type = user_company.try(:bussiness_type)
      communication_send_condition_and_count = CommunicationSendConditionAndCount.find_by(
        communication_identifier: "ReminderInvitationToDownloadAppPush",
        communication_type: "SMS",
        user_id: user.id
      )
      count_threshold = 10000000
      dynamic_vars = {'user_name' => user.name}

      if (communication_send_condition_and_count && user_company && ((DateTime.now.cweek % 2) != 0) && (DateTime.now.strftime("%A").downcase == "friday"))
      # if (communication_send_condition_and_count && user_company && (DateTime.now.strftime("%A").downcase == "friday"))
        if company_type == "import" # for buyer
          # # SmsHelper.construct_conditional_sms("ReminderInvitationToDownloadAppSms", "SMS", "buyer", user, company_type, count_threshold)
          PushHelper.construct_conditional_push("ReminderInvitationToDownloadAppPush", "Push", "buyer", user, company_type, count_threshold, dynamic_vars)
        elsif company_type == "export" # for vendor
          # # SmsHelper.construct_conditional_sms("ReminderInvitationToDownloadAppSms", "SMS", "vendor", user, company_type, count_threshold)
          PushHelper.construct_conditional_push("ReminderInvitationToDownloadAppPush", "Push", "vendor", user, company_type, count_threshold, dynamic_vars)
        end
      end
    end
  end

end
