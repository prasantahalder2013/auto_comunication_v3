class TmVendor::BirdsEyeView
  def self.perform
    User.activated_vendors.each do |user|

      if user.token.present?
        Rails.logger.info "token:#{user.token}"
        Rails.logger.info "#{Figaro.env.api_host}/vendor_api_v1/transactions/showbirdoverview/#{user.company_id}"
        user_company = user.company
        company_type = user_company.try(:bussiness_type)
        count_threshold = 100000000

        begin
          # if (user_company && (["monday","wednesday","friday"].include?(DateTime.now.strftime("%A").downcase)))
          if (user_company)
            # https://api.mewamundy.com/api_v4/transactions/showbirdoverview/380?status=active

            curl_command = "curl -H \"token:#{user.token}\" #{Figaro.env.api_host}/vendor_api_v1/transactions/showbirdoverview/#{user.company_id}"
            Rails.logger.info "Executing curl request: #{curl_command}"

            res = %x[#{curl_command}]
            response = JSON.parse(res)
            Rails.logger.info "response:#{response}"
            if response["body"]["details"] && (response["body"]["details"].size > 0)
              enc_company_id = Base64.urlsafe_encode64(user.company_id.to_s)
              data_hash = {
                "user_name" => user.name,
                "birds_eye_view_url" => "https://web.mscmetalmann.com/birds_eye_view/#{enc_company_id}",
                "app_link" => ENV["vendor_app_store_url"],
                "birds_eye_views" => response["body"]["details"]
              }
              EmailHelper.construct_conditional_email("BirdsEyeViewEmail", "Email", "vendor", user, company_type, count_threshold, data_hash)
              EmailHelper.construct_conditional_inapp_email("BirdsEyeViewEmail", "Email", "vendor", user, company_type, count_threshold, data_hash)
            end
          end
        rescue Exception => e
          Rails.logger.info "Unable to execute the API calls."
        end

      end
    end
  end
end
