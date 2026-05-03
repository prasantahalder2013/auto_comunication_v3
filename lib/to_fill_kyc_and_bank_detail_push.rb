class ToFillKycAndBankDetailPush
  def self.perform
    puts "performing To Fill KYC & Bank Details SMS job."
    users = User.where(otp_status: "success", active_status: "active", terms_conditions: "agree").where.not(rating: ["negative", "unknown"])
    
    users.each do |user|
      user_company = user.company
      company_type = user_company.try(:bussiness_type)
      count_threshold = 10000000     
      dynamic_vars = {"user_name" => user.name}   

      if user.kyc_not_uploaded || user.bank_not_uploaded
        
        # fire notification after every 15 days
        if (user_company && ((Date.today.month_week % 2) == 0) && (DateTime.now.strftime("%A").downcase == "friday"))
        
          if company_type == "import" # for buyer                             
            PushHelper.construct_conditional_push("ToFillKycAndBankDetailPush", "Push", "buyer", user, company_type, count_threshold, dynamic_vars)
          elsif company_type == "export" # for vendor
            PushHelper.construct_conditional_push("ToFillKycAndBankDetailPush", "Push", "vendor", user, company_type, count_threshold, dynamic_vars)
          end   

        end
        
      end        
    end       
  end    
end



