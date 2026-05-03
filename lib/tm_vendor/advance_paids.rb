class TmVendor::AdvancePaids
  def self.populate
    V::AdvancePaid.all.each do |gpc|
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
          'port_name' => gpc.port_name,
          'advance_amount' => gpc.vendor_advance_amount_paid,
          'purchase_contract_no' => gpc.vendorside_contract_number
        }

        # if (user_company && (["monday", "wednesday","friday"].include?(DateTime.now.strftime("%A").downcase)))
        if (user_company)
          PushHelper.construct_conditional_push("V_AdvancePaidPush", "Push", "vendor", user, company_type, count_threshold, dynamic_vars)
        end

        # if (user_company && (["thursday"].include?(DateTime.now.strftime("%A").downcase)))
        # if (user_company)
        #   # SmsHelper.construct_conditional_sms("V_AdvancePaidSMS", "SMS", "vendor", user, company_type, count_threshold, dynamic_vars)
        # end

        # if (user_company && (["thursday"].include?(DateTime.now.strftime("%A").downcase)))
        if (user_company)
            # Preview Content
            # Advance of USD {{100}} has been paid to your company bank account towards Contract {{1CGR4W}}, for your sale of {{4}} MT {{Iron}}.
            # Please acknowledge its receipt in MSC Metalmann’s Transaction Manager section.
            whatsapp_dynamic_vars = [
              {
                "type": "text",
                "text": gpc.vendor_advance_amount_paid
              },
              {
                "type": "text",
                "text": gpc.vendorside_contract_number
              },
              {
                "type": "text",
                "text": gpc.bid_quantity
              },
              {
                "type": "text",
                "text": gpc.material
              }
            ]
            button_1 = nil
            button_2 = nil
            WhatsappHelper.construct_conditional_whatsapp("V_AdvancePaidWhatsapp", "Whatsapp", "buyer", user, company_type, count_threshold, whatsapp_dynamic_vars, button_1, button_2)
        end

        if (user_company && (["tuesday","thursday","saturday"].include?(DateTime.now.strftime("%A").downcase)))
          EmailHelper.construct_conditional_email("V_AdvancePaidEmail", "Email", "vendor", user, company_type, count_threshold, dynamic_vars)
          EmailHelper.construct_conditional_inapp_email("V_AdvancePaidEmail", "Email", "vendor", user, company_type, count_threshold, dynamic_vars)
        end

      end
    end
  end
end


# Advance of USD {{advance_amount}} has been paid to your company bank account towards
# Contract {{purchase_contract_no}}, for your sale of {{qty}} MT {{product}}.
# Please acknowledge its receipt in MSC Metalmann’s
# Transaction Manager section.  https://bit.ly/3VkrKQS
