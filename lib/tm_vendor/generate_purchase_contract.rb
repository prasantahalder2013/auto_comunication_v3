class TmVendor::GeneratePurchaseContract
  def self.populate
    V::GeneratePurchaseContract.all.each do |gpc|
      company = Company.find(gpc.vendor_company_id)
      company.users.each do |user|
        user_company = company
        company_type = user_company.try(:bussiness_type)
        count_threshold = 100000000

        dynamic_vars = {'contract_no' => gpc.vendorside_contract_number,
          'user_name' => user.name,
          'qty' => gpc.bid_quantity,
          'product' => gpc.material,
          'per_mt_rate' => gpc.vendorside_price_perMT,
          'port_name' => gpc.port_name}

        # if (user_company && (["monday", "wednesday","friday"].include?(DateTime.now.strftime("%A").downcase)))
        if (user_company)
          PushHelper.construct_conditional_push("V_GeneratePurchaseContractPush", "Push", "vendor", user, company_type, count_threshold, dynamic_vars)
        end

        # if (user_company && (["thursday"].include?(DateTime.now.strftime("%A").downcase)))
        # if (user_company)
        #   # SmsHelper.construct_conditional_sms("V_GeneratePurchaseContractSMS", "SMS", "vendor", user, company_type, count_threshold, dynamic_vars)
        # end

        # if (user_company && (["tuesday","thursday","saturday"].include?(DateTime.now.strftime("%A").downcase)))
        if (user_company)
          EmailHelper.construct_conditional_email("V_GeneratePurchaseContractEmail", "Email", "vendor", user, company_type, count_threshold, dynamic_vars)
          EmailHelper.construct_conditional_inapp_email("V_GeneratePurchaseContractEmail", "Email", "vendor", user, company_type, count_threshold, dynamic_vars)
        end

      end
    end
  end
end


# Please download the Purchase Contract Number {{contract_no}} and upload its signed copy for your sale of
# {{qty}} MT {{product}} @ USD  {{per_mt_rate}} (Rate Per MT) {{port_name}}
# so the transaction can be processed further.  https://bit.ly/3VkrKQS
