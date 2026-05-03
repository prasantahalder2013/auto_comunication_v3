class TmVendor::UpdateLoadingDetailsLoadphotos
  def self.populate
    # V::UpdateLoadingDetailsLoadphoto
    V::UpdateLoadingDetailsLoadphoto.all.each do |gpc|
      company = Company.find(gpc.vendor_company_id)
      company.users.each do |user|
        user_company = company
        company_type = user_company.try(:bussiness_type)
        count_threshold = 100000000

        dynamic_vars = {'user_name' => user.name,'contract_no' => gpc.vendorside_contract_number,'qty' => gpc.bid_quantity,'product' => gpc.material,'per_mt_rate' => gpc.vendorside_price_perMT,'port_name' => gpc.port_name}

        # if (user_company && (["wednesday","friday"].include?(DateTime.now.strftime("%A").downcase)))
        if (user_company)
          PushHelper.construct_conditional_push("V_UpdateLoadingDetailsPhotosPush", "Push", "vendor", user, company_type, count_threshold, dynamic_vars)
        end

        # if (user_company && (["friday"].include?(DateTime.now.strftime("%A").downcase)))
        # if (user_company)
        #   # SmsHelper.construct_conditional_sms("V_UpdateLoadingDetailsPhotosSMS", "SMS", "vendor", user, company_type, count_threshold, dynamic_vars)
        # end

        # if (user_company && (["tuesday","thursday"].include?(DateTime.now.strftime("%A").downcase)))
        if (user_company)
          EmailHelper.construct_conditional_email("V_UpdateLoadingDetailsPhotosEmail", "Email", "vendor", user, company_type, count_threshold, dynamic_vars)
          EmailHelper.construct_conditional_inapp_email("V_UpdateLoadingDetailsPhotosEmail", "Email", "vendor", user, company_type, count_threshold, dynamic_vars)
        end

      end
    end
  end
end
