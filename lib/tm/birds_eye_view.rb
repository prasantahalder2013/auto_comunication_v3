class Tm::BirdsEyeView
  def self.perform
    User.activated_buyers.each do |user|
      # === Branch: token presence ===
      next if user.token.length == 0

      Rails.logger.info "token:#{user.token}"
      Rails.logger.info "#{Figaro.env.api_host}/api_v4/transactions/showoverview/#{user.company_id}"
      user_company = user.company
      company_type = user_company.try(:bussiness_type)
      count_threshold = 100000000

      # === Per-user logger ===
      logger = MongoNotificationLogger.new(
        notification_type: "BirdsEyeView",
        meta: {
          user_id: user.id,
          user_name: user.name,
          company_id: user_company&.id,
          company_name: user_company&.name,
          company_type: company_type
        }
      )

      current_day = DateTime.now.strftime("%A").downcase
      allowed_days = ["monday", "wednesday", "friday"]
      day_match = allowed_days.include?(current_day)
      has_user_company = user_company.present?

      logger.log_data_extraction(source: "user", field: "token_length", value: user.token.length, description: "Token length (>0 required)")
      logger.log_data_extraction(source: "user", field: "company_id", value: user.company_id)
      logger.log_data_extraction(source: "user.company", field: "id", value: user_company&.id)
      logger.log_data_extraction(source: "user_company.bussiness_type", field: "value", value: company_type)
      logger.log_data_extraction(source: "DateTime.now", field: "day_of_week", value: current_day, description: "Job runs only on monday/wednesday/friday")

      logger.set_computed(:current_day, current_day)
      logger.set_computed(:allowed_days, allowed_days)
      logger.set_computed(:day_match, day_match)
      logger.set_computed(:user_company_present, has_user_company)

      # === Combined branch: user_company AND day_match ===
      logger.evaluate_condition(:birds_eye_view_eligibility, name: "user_company_present", actual: has_user_company, expected: true, description: "User must have a company.", extra: { variables: { "user.company" => user_company&.id } })
      logger.evaluate_condition(:birds_eye_view_eligibility, name: "day_is_mwf", actual: day_match, expected: true, description: "Today must be monday, wednesday or friday.", extra: { variables: { "current_day" => current_day, "allowed_days" => allowed_days } })

      eligibility_met = has_user_company && day_match
      logger.finalize_group(:birds_eye_view_eligibility, triggered: eligibility_met)

      logger.log_branch(
        path: "user_company_and_day_check",
        condition_expression: "user_company && [monday|wednesday|friday].include?(today)",
        result: eligibility_met,
        branch_taken: eligibility_met ? "fetch_birds_eye_view" : "skip_user",
        reason: eligibility_met ? "User has company and today is a run-day" : "Either no company (#{!has_user_company}) or wrong day (#{!day_match}, today=#{current_day})",
        context: { user_company_present: has_user_company, current_day: current_day }
      )

      api_url = "#{Figaro.env.api_host}/api_v4/transactions/showbirdoverview/#{user.company_id}?status=active"
      curl_cmd = "curl -H \"token:#{user.token}\" #{api_url}"

      begin
        if eligibility_met
          # https://api.mewamundy.com/api_v4/transactions/showbirdoverview/380?status=active

          res = %x[curl -H "token:#{user.token}" #{Figaro.env.api_host}/api_v4/transactions/showbirdoverview/#{user.company_id}?status=active]
          response = JSON.parse(res)

          logger.log_api(step: "fetch_birds_eye_view", method: "GET", endpoint: "/api_v4/transactions/showbirdoverview/#{user.company_id}?status=active", full_url: api_url, curl_command: curl_cmd, response_body: response)

          # === Branch: details presence ===
          has_body = response["body"].present?
          has_details = has_body && response["body"]["details"].present?
          details_size = has_details ? response["body"]["details"].size : 0
          details_has_items = details_size > 0

          logger.log_data_extraction(source: "response.body", field: "details", value: { count: details_size, present: has_details }, description: "Birds-eye-view details array")

          logger.log_branch(
            path: "details_presence_and_size",
            condition_expression: "response['body']['details'] && response['body']['details'].size > 0",
            result: details_has_items,
            branch_taken: details_has_items ? "send_email" : "skip_email",
            reason: details_has_items ? "API returned #{details_size} details items, sending email" : "API returned no details items",
            context: { has_body: has_body, has_details: has_details, details_size: details_size }
          )

          if response["body"]["details"] && (response["body"]["details"].size > 0)
            enc_company_id = Base64.urlsafe_encode64(user.company_id.to_s)
            data_hash = {
              "user_name" => user.name,
              "birds_eye_view_url" => "https://web.themetalmann.com/birds_eye_view/#{enc_company_id}",
              "app_link" => ENV["buyer_app_store_url"],
              "birds_eye_views" => response["body"]["details"]
            }

            logger.set_computed(:enc_company_id, enc_company_id)
            logger.set_computed(:birds_eye_view_url, "https://web.themetalmann.com/birds_eye_view/#{enc_company_id}")
            logger.set_computed(:details_count, details_size)

            EmailHelper.construct_conditional_email("BirdsEyeViewEmail", "Email", "buyer", user, company_type, count_threshold, data_hash)
            logger.log_notification(channel: "Email", template: "BirdsEyeViewEmail", sent: true, dynamic_vars: data_hash)

            EmailHelper.construct_conditional_inapp_email("BirdsEyeViewEmail", "Email", "buyer", user, company_type, count_threshold, data_hash)
            logger.log_notification(channel: "InAppEmail", template: "BirdsEyeViewEmail", sent: true, dynamic_vars: data_hash)

            logger.set_decision(
              pending_triggered: true,
              reminder_triggered: false,
              summary: "BirdsEyeView TRIGGERED for user_id=#{user.id}, company_id=#{user.company_id}. Email and InAppEmail sent with #{details_size} details.",
              condition_variables: {
                "user.id" => user.id,
                "user_company.present?" => has_user_company,
                "current_day" => current_day,
                "details_count" => details_size
              }
            )
          else
            logger.log_notification(channel: "Email", template: "BirdsEyeViewEmail", sent: false, reason: "API returned no details items")
            logger.log_notification(channel: "InAppEmail", template: "BirdsEyeViewEmail", sent: false, reason: "API returned no details items")
            logger.set_skipped("API returned no details items")
            logger.set_decision(pending_triggered: false, reminder_triggered: false, summary: "Skipped: no details from API")
          end
        else
          logger.log_api(step: "fetch_birds_eye_view", method: "GET", endpoint: "/api_v4/transactions/showbirdoverview/#{user.company_id}", full_url: api_url, curl_command: curl_cmd, response_body: { reason: "skipped" }, status: "skipped")
          logger.set_skipped(eligibility_met ? "?" : "Eligibility not met (user_company=#{has_user_company}, day_match=#{day_match} for #{current_day})")
          logger.set_decision(pending_triggered: false, reminder_triggered: false, summary: "Skipped: not eligible (day=#{current_day}, user_company=#{has_user_company})")
        end
      rescue Exception => e
        Rails.logger.info "Unable to execute the API calls."
        logger.log_api(step: "fetch_birds_eye_view", method: "GET", endpoint: "/api_v4/transactions/showbirdoverview/#{user.company_id}", full_url: api_url, curl_command: curl_cmd, response_body: nil, status: "exception")
        logger.set_skipped("Exception raised during processing: #{e.class.name} - #{e.message}")
        logger.set_decision(pending_triggered: false, reminder_triggered: false, summary: "Exception: #{e.class.name} - #{e.message}")
      end

      logger.save
    end
  end
end
