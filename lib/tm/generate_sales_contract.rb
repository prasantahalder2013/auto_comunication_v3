class Tm::GenerateSalesContract
  def self.perform
    puts "performing GenerateSalesContract Email,SMS,Push job."

    buyers = User.activated_buyers

    buyers.each do |user|
      # === Branch: token presence ===
      next if user.token.length == 0

      Rails.logger.info "token:#{user.token}"
      Rails.logger.info "#{ENV['api_host']}/api_v4/getNonGeneratedSalesContracts"

      api_url = "#{ENV['api_host']}/api_v4/getNonGeneratedSalesContracts"
      curl_cmd = "curl -H \"token:#{user.token}\" #{api_url}"
      res = %x[curl -H "token:#{user.token}" #{ENV['api_host']}/api_v4/getNonGeneratedSalesContracts]
      Rails.logger.info res
      Rails.logger.info "----------------------------------------------------------------------------------"

      begin
        response = JSON.parse(res)

        # === Branch: response is a Hash ===
        unless response.is_a?(Hash)
          logger = MongoNotificationLogger.new(
            notification_type: "GenerateSalesContract",
            meta: {
              user_id: user.id,
              user_name: user.name
            }
          )
          logger.log_api(step: "fetch_non_generated_sales_contracts", method: "GET", endpoint: "/api_v4/getNonGeneratedSalesContracts", full_url: api_url, curl_command: curl_cmd, response_body: response, status: "non_hash_response")
          logger.log_branch(path: "response_is_hash", condition_expression: "response.is_a?(Hash)", result: false, branch_taken: "skipped_user", reason: "API response is not a Hash, cannot process", context: { response_class: response.class.name })
          logger.set_skipped("API response is not a Hash. Class: #{response.class.name}")
          logger.set_decision(pending_triggered: false, reminder_triggered: false, summary: "Skipped: response is not a Hash")
          logger.save
          next
        end

        @response_body = response["body"]

        # === Branch: response_body is Array ===
        body_is_array = @response_body.is_a?(Array)
        unless body_is_array
          logger = MongoNotificationLogger.new(
            notification_type: "GenerateSalesContract",
            meta: { user_id: user.id, user_name: user.name }
          )
          logger.log_api(step: "fetch_non_generated_sales_contracts", method: "GET", endpoint: "/api_v4/getNonGeneratedSalesContracts", full_url: api_url, curl_command: curl_cmd, response_body: response, status: "body_not_array")
          logger.log_branch(path: "response_body_is_array", condition_expression: "@response_body.is_a?(Array)", result: false, branch_taken: "skipped_user", reason: "response['body'] is not an Array", context: { body_class: @response_body.class.name })
          logger.set_skipped("response['body'] is not an Array. Class: #{@response_body.class.name}")
          logger.set_decision(pending_triggered: false, reminder_triggered: false, summary: "Skipped: response body is not an Array")
          logger.save
          next
        end

        if @response_body.is_a?(Array)
          @response_body.each_with_index do |item, idx|
            # === Branch: pending_generation state ===
            is_pending = item["sales_contract_state"] == "pending_generation"

            unless is_pending
              # Log this skip via a per-item logger
              logger = MongoNotificationLogger.new(
                notification_type: "GenerateSalesContract",
                meta: {
                  user_id: user.id,
                  user_name: user.name,
                  sc_id: item["sc_id"]
                }
              )
              logger.log_api(step: "fetch_non_generated_sales_contracts", method: "GET", endpoint: "/api_v4/getNonGeneratedSalesContracts", full_url: api_url, curl_command: curl_cmd, response_body: { items_count: @response_body.size })
              logger.log_loop_iteration(loop_name: "non_generated_contracts_loop", index: idx, item_id: item["sc_id"], action: "skipped", reason: "sales_contract_state is '#{item['sales_contract_state']}', not 'pending_generation'", context: { sales_contract_state: item["sales_contract_state"] })
              logger.set_skipped("sales_contract_state is not 'pending_generation' (got '#{item['sales_contract_state']}')")
              logger.set_decision(pending_triggered: false, reminder_triggered: false, summary: "Skipped: not pending generation")
              logger.save
              next
            end

            sales_contract = SalesContract.find(item["sc_id"])
            user_company = user.company
            company_type = user_company.try(:bussiness_type)
            count_threshold = 100000000
            u_bid = sales_contract.user_bid
            preference = sales_contract.preference

            # === Per-contract logger ===
            logger = MongoNotificationLogger.new(
              notification_type: "GenerateSalesContract",
              meta: {
                user_id: user.id,
                user_name: user.name,
                company_id: user_company&.id,
                company_name: user_company&.name,
                company_type: company_type,
                sales_contract_id: sales_contract.id,
                sales_contract_number: sales_contract.contract_number,
                transaction_id: sales_contract.transaction_id,
                total_items_in_response: @response_body.size,
                item_index: idx
              }
            )

            logger.log_api(step: "fetch_non_generated_sales_contracts", method: "GET", endpoint: "/api_v4/getNonGeneratedSalesContracts", full_url: api_url, curl_command: curl_cmd, response_body: { items_count: @response_body.size })

            logger.log_loop_iteration(loop_name: "non_generated_contracts_loop", index: idx, item_id: item["sc_id"], action: "matched", reason: "sales_contract_state is 'pending_generation'", context: { sales_contract_state: item["sales_contract_state"] })

            logger.log_data_extraction(source: "api_response_item", field: "sc_id", value: item["sc_id"], description: "Sales contract ID from API")
            logger.log_data_extraction(source: "api_response_item", field: "sales_contract_state", value: item["sales_contract_state"], description: "Should be 'pending_generation' to trigger")
            logger.log_data_extraction(source: "SalesContract.find", field: "id", value: sales_contract.id, description: "Loaded SalesContract by id=#{item['sc_id']}")
            logger.log_data_extraction(source: "SalesContract", field: "contract_number", value: sales_contract.contract_number)
            logger.log_data_extraction(source: "SalesContract", field: "modified", value: sales_contract.modified)
            logger.log_data_extraction(source: "user.company", field: "id", value: user_company&.id)
            logger.log_data_extraction(source: "user_company.bussiness_type", field: "value", value: company_type)
            logger.log_data_extraction(source: "sales_contract.user_bid", field: "bid_quantity", value: u_bid.bid_quantity)
            logger.log_data_extraction(source: "sales_contract.user_bid", field: "bid_amount", value: u_bid.bid_amount)
            logger.log_data_extraction(source: "sales_contract.preference", field: "name", value: preference.name)

            logger.set_computed(:user_company_present, user_company.present?)
            logger.set_computed(:company_type, company_type)
            logger.set_computed(:count_threshold, count_threshold)

            dynamic_vars = {'user_name' => user.name, 'app_link' => ENV["buyer_app_store_url"],'qty' => u_bid.bid_quantity, 'product' => preference.name, 'purchase_date' => sales_contract.modified.strftime("%d %B, %Y"), 'sales_contract_number' => sales_contract.contract_number}
            logger.set_computed(:dynamic_vars, dynamic_vars)

            # === Evaluate eligibility ===
            logger.evaluate_condition(:generate_sales_contract_eligibility, name: "is_pending_generation", actual: is_pending, expected: true, description: "Item state must be 'pending_generation'.", extra: { variables: { "item['sales_contract_state']" => item["sales_contract_state"] } })
            logger.evaluate_condition(:generate_sales_contract_eligibility, name: "user_company_present", actual: user_company.present?, expected: true, description: "User must have a company to send notifications.", extra: { variables: { "user.company" => user_company&.id, "user_company.present?" => user_company.present? } })
            eligibility_met = is_pending && user_company.present?
            logger.finalize_group(:generate_sales_contract_eligibility, triggered: eligibility_met)

            # === Branch: user_company gate ===
            has_user_company = user_company.present?
            logger.log_branch(path: "user_company_presence", condition_expression: "user_company.present?", result: has_user_company, branch_taken: has_user_company ? "send_notifications" : "skip_notifications", reason: has_user_company ? "User has a company — proceeding to send notifications" : "User has no company — notifications gated by user_company check would not fire", context: { user_id: user.id, user_company_id: user_company&.id })

            # if (user_company)
            #   # SmsHelper.construct_conditional_sms("GenerateSalesContractSms", "SMS", "buyer", user, company_type, count_threshold, dynamic_vars)
            # end
            logger.log_notification(channel: "SMS", template: "GenerateSalesContractSms", sent: false, reason: "Commented out in source", dynamic_vars: nil)

            if (user_company)
              EmailHelper.construct_conditional_email("GenerateSalesContractEmail", "Email", "buyer", user, company_type, count_threshold, dynamic_vars)
              logger.log_notification(channel: "Email", template: "GenerateSalesContractEmail", sent: true, dynamic_vars: dynamic_vars)
              EmailHelper.construct_conditional_inapp_email("GenerateSalesContractEmail", "Email", "buyer", user, company_type, count_threshold, dynamic_vars)
              logger.log_notification(channel: "InAppEmail", template: "GenerateSalesContractEmail", sent: true, dynamic_vars: dynamic_vars)
            else
              logger.log_notification(channel: "Email", template: "GenerateSalesContractEmail", sent: false, reason: "user_company not present")
              logger.log_notification(channel: "InAppEmail", template: "GenerateSalesContractEmail", sent: false, reason: "user_company not present")
            end

            if (user_company)
              PushHelper.construct_conditional_push("GenerateSalesContractPush", "Push", "buyer", user, company_type, count_threshold, dynamic_vars)
              logger.log_notification(channel: "Push", template: "GenerateSalesContractPush", sent: true, dynamic_vars: dynamic_vars)
            else
              logger.log_notification(channel: "Push", template: "GenerateSalesContractPush", sent: false, reason: "user_company not present")
            end

            if (user_company)
              whatsapp_dynamic_vars = [
                {
                  "type": "text",
                  "text": u_bid.bid_quantity
                },
                {
                  "type": "text",
                  "text": preference.name
                },
                {
                  "type": "text",
                  "text": Vw::MmOffer.negotiation_price_to_buyer_from_vendor(user.id, sales_contract.organizationId, sales_contract.bid.id, u_bid.bid_amount)
                }
              ]
              button_1 = "generatesalescontract&transaction_id=#{sales_contract.transaction_id}&salescontract_id=#{sales_contract.id}"
              button_2 = nil
              WhatsappHelper.construct_conditional_whatsapp("GenerateSalesContractWhatsapp", "Whatsapp", "buyer", user, company_type, count_threshold, whatsapp_dynamic_vars, button_1, button_2)
              logger.log_notification(channel: "Whatsapp", template: "GenerateSalesContractWhatsapp", sent: true, dynamic_vars: { whatsapp_dynamic_vars: whatsapp_dynamic_vars, button_1: button_1 })
            else
              logger.log_notification(channel: "Whatsapp", template: "GenerateSalesContractWhatsapp", sent: false, reason: "user_company not present")
            end

            logger.set_decision(
              pending_triggered: eligibility_met,
              reminder_triggered: false,
              summary: "GenerateSalesContract for sales_contract=#{sales_contract.contract_number}, user_id=#{user.id}. eligibility_met=#{eligibility_met}.",
              condition_variables: {
                "user.id" => user.id,
                "user_company.present?" => has_user_company,
                "company_type" => company_type,
                "sales_contract.id" => sales_contract.id,
                "sales_contract.contract_number" => sales_contract.contract_number,
                "is_pending_generation" => is_pending
              }
            )

            logger.save

          end
        end

      rescue Exception => e
        Rails.logger.info e
        Rails.logger.info e.message

        logger = MongoNotificationLogger.new(
          notification_type: "GenerateSalesContract",
          meta: { user_id: user.id, user_name: user.name }
        )
        logger.log_api(step: "fetch_non_generated_sales_contracts", method: "GET", endpoint: "/api_v4/getNonGeneratedSalesContracts", full_url: api_url, curl_command: curl_cmd, response_body: nil, status: "exception")
        logger.set_skipped("Exception raised during processing: #{e.class.name} - #{e.message}")
        logger.set_decision(pending_triggered: false, reminder_triggered: false, summary: "Exception: #{e.class.name} - #{e.message}")
        logger.save
      end
    end

  end
end
