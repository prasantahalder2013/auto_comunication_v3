class TmVendor::UploadPerformaInvoice
  def self.populate
    V::UploadPerformaInvoice.all.each do |gpc|
      company = Company.find(gpc.vendor_company_id)
      company.users.each do |user|
        user_company = company
        company_type = user_company.try(:bussiness_type)
        count_threshold = 100000000

        dynamic_vars = {'user_name' => user.name,'contract_no' => gpc.vendorside_contract_number,'qty' => gpc.bid_quantity,'product' => gpc.material,'per_mt_rate' => gpc.vendorside_price_perMT,'port_name' => gpc.port_name}

        # if (user_company && (["monday"].include?(DateTime.now.strftime("%A").downcase)))
        if (user_company)
          PushHelper.construct_conditional_push("V_UploadPerformaInvoicePush", "Push", "vendor", user, company_type, count_threshold, dynamic_vars)
        end

        # if (user_company && (["thursday"].include?(DateTime.now.strftime("%A").downcase)))
        #   # SmsHelper.construct_conditional_sms("V_UploadPerformaInvoiceSMS", "SMS", "buyer", user, company_type, count_threshold, dynamic_vars)
        # end

        # if (user_company && (["monday"].include?(DateTime.now.strftime("%A").downcase)))
        if (user_company)
          EmailHelper.construct_conditional_email("V_UploadPerformaInvoiceEmail", "Email", "vendor", user, company_type, count_threshold, dynamic_vars)
          EmailHelper.construct_conditional_inapp_email("V_UploadPerformaInvoiceEmail", "Email", "vendor", user, company_type, count_threshold, dynamic_vars)
        end

      end
    end
  end
end


# Please upload your Performa Invoice of Purchase Contract Number {{contract_no}} for your sale of
#  {{qty}} MT {{product}} @ USD  {{per_mt_rate}} (Rate Per MT) {{port_name}}
#  so that the Advance Payment can be made to you. https://bit.ly/3VkrKQS
