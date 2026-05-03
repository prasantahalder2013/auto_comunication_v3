class ReminderInvitationToDownloadAppEmail
  
  def self.perform
    puts "performing Reminder Invitation to Download App Email job."
    users = User.where(rating: "positive", otp_status: nil, otp_response: nil)
    
    users.each do |user|
      user_company = user.company
      company_type = user_company.try(:bussiness_type)
      communication_send_condition_and_count = CommunicationSendConditionAndCount.find_by(
        communication_identifier: "InvitationToDownloadAppEmail", 
        communication_type: "Email", 
        user_id: user.id
      )       
      count_threshold = 10000000
      dynamic_vars = {'user_name' => user.name}
    
      # fire notification after every 15 days
      if (communication_send_condition_and_count && user_company && ((DateTime.now.cweek % 2) == 0) && (DateTime.now.strftime("%A").downcase == "tuesday"))
                  
        if company_type == "import" # for buyer
          EmailHelper.construct_conditional_email("ReminderInvitationToDownloadAppEmail", "Email", "buyer", user, company_type, count_threshold, dynamic_vars)
        elsif company_type == "export" # for vendor  
          EmailHelper.construct_conditional_email("ReminderInvitationToDownloadAppEmail", "Email", "vendor", user, company_type, count_threshold, dynamic_vars)
        end         
      end      
    end    
  end
  
end