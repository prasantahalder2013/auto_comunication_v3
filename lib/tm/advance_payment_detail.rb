class Tm::AdvancePaymentDetail
  def self.perform
    # === Branch: alternate-day check (yday must be odd) ===
    today_yday = Date.today.yday
    is_odd_day = today_yday.odd?
    unless is_odd_day
      puts "Skipping AdvancePaymentDetail — runs on alternate days only."
      logger = MongoNotificationLogger.new(
        notification_type: "AdvancePaymentDetail",
        meta: { run_at: Time.now }
      )
      logger.log_branch(
        path: "alternate_day_check",
        condition_expression: "Date.today.yday.odd?",
        result: is_odd_day,
        branch_taken: "skipped_run",
        reason: "Job runs on alternate days only — today's yday=#{today_yday} is even",
        context: { today_yday: today_yday, today: Date.today.to_s }
      )
      logger.set_skipped("Today's yday=#{today_yday} is even — runs on alternate (odd) days only")
      logger.set_decision(pending_triggered: false, reminder_triggered: false, summary: "Skipped: even-day, alternate-day job")
      logger.save
      return
    end

    puts "performing AdvancePaymentDetail Email,SMS,Push job."

    buyers = User.activated_buyers

    buyers.each do |user|
      Rails.logger.info "token:#{user.token}"
      Rails.logger.info "#{Figaro.env.api_host}/api_v4/checkIfBuyerAdvancePending"

      api_url = "#{Figaro.env.api_host}/api_v4/checkIfBuyerAdvancePending"
      curl_cmd = "curl -H \"token:#{user.token}\" #{api_url}"
      res = %x[curl -H "token:#{user.token}" #{Figaro.env.api_host}/api_v4/checkIfBuyerAdvancePending]

      begin
        response = JSON.parse(res) || []
        @response_body = response["others"]

        Rails.logger.info @response_body

        # === Branch: response_body present and any ===
        body_present = @response_body && @response_body.any?

        unless body_present
          logger = MongoNotificationLogger.new(
            notification_type: "AdvancePaymentDetail",
            meta: {
              user_id: user.id,
              user_name: user.name
            }
          )
          logger.log_api(step: "checkIfBuyerAdvancePending", method: "GET", endpoint: "/api_v4/checkIfBuyerAdvancePending", full_url: api_url, curl_command: curl_cmd, response_body: response, status: "no_pending_payments")
          logger.log_branch(path: "advance_pending_presence", condition_expression: "@response_body && @response_body.any?", result: false, branch_taken: "skipped_user", reason: "API returned no pending advance payments", context: { response_others: @response_body, response_message: response['message'] })
          logger.set_skipped("API returned no pending advance payments")
          logger.set_decision(pending_triggered: false, reminder_triggered: false, summary: "Skipped: no pending advance payments")
          logger.save
          next
        end

        if @response_body && @response_body.any?
          user_company = user.company
          company_type = user_company.try(:bussiness_type)
          count_threshold = 100000000

          @response_body.each_with_index do |payment_detail, idx|
            # transaction = Transaction.find(payment_detail["transaction_id"])
            sales_contract = SalesContract.find_by(contract_number: payment_detail["salescontract_number"])
            u_bid = sales_contract.user_bid
            # total_advance_payable = payment_detail["total_advance_require"]
            # total_bid_amount = payment_detail["total_bid_amount"]
            preference = sales_contract.preference
            balance_advance_payment = payment_detail["balance_advance_payment"]
            # region = sales_contract.region
            # per_mt_price = (total_bid_amount.to_f / u_bid.bid_quantity.to_f).round(2)

            # === Per-payment_detail logger ===
            logger = MongoNotificationLogger.new(
              notification_type: "AdvancePaymentDetail",
              meta: {
                user_id: user.id,
                user_name: user.name,
                company_id: user_company&.id,
                company_name: user_company&.name,
                company_type: company_type,
                sales_contract_id: sales_contract&.id,
                sales_contract_number: sales_contract&.contract_number,
                transaction_id: sales_contract&.transaction_id,
                container_id: sales_contract&.container_id,
                payment_detail_index: idx,
                total_pending_payments: @response_body.size
              }
            )

            logger.log_api(step: "checkIfBuyerAdvancePending", method: "GET", endpoint: "/api_v4/checkIfBuyerAdvancePending", full_url: api_url, curl_command: curl_cmd, response_body: { pending_count: @response_body.size })

            logger.log_loop_iteration(loop_name: "advance_pending_payments_loop", index: idx, item_id: payment_detail["salescontract_number"], action: "matched", reason: "Processing payment_detail entry", context: { salescontract_number: payment_detail["salescontract_number"], balance_advance_payment: balance_advance_payment })

            logger.log_data_extraction(source: "payment_detail", field: "salescontract_number", value: payment_detail["salescontract_number"])
            logger.log_data_extraction(source: "payment_detail", field: "balance_advance_payment", value: balance_advance_payment, description: "Outstanding advance payment amount")
            logger.log_data_extraction(source: "SalesContract.find_by", field: "contract_number", value: sales_contract&.contract_number, description: "Looked up SalesContract by contract_number=#{payment_detail['salescontract_number']} — #{sales_contract ? 'FOUND' : 'NOT FOUND'}")
            logger.log_data_extraction(source: "sales_contract.user_bid", field: "bid_quantity", value: u_bid.bid_quantity)
            logger.log_data_extraction(source: "sales_contract.preference", field: "name", value: preference.name)
            logger.log_data_extraction(source: "sales_contract", field: "modified", value: sales_contract.modified)
            logger.log_data_extraction(source: "user.company", field: "id", value: user_company&.id)
            logger.log_data_extraction(source: "user_company.bussiness_type", field: "value", value: company_type)

            logger.set_computed(:user_company_present, user_company.present?)
            logger.set_computed(:company_type, company_type)
            logger.set_computed(:count_threshold, count_threshold)
            logger.set_computed(:balance_advance_payment, balance_advance_payment)
            logger.set_computed(:bid_quantity, u_bid.bid_quantity)

            dynamic_vars = {'user_name' => user.name, 'app_link' => ENV["buyer_app_store_url"], 'qty' => u_bid.bid_quantity, 'advance_amount' => balance_advance_payment, 'product' => preference.name, 'purchase_date' => sales_contract.modified.strftime("%d %B, %Y"), 'sales_contract_number' => sales_contract.contract_number}
            logger.set_computed(:dynamic_vars, dynamic_vars)

            Rails.logger.info "=========================================================================================="
            Rails.logger.info dynamic_vars
            Rails.logger.info "=========================================================================================="

            # === Evaluate eligibility ===
            logger.evaluate_condition(:advance_payment_eligibility, name: "sales_contract_exists", actual: sales_contract.present?, expected: true, description: "SalesContract must exist for payment_detail.salescontract_number.", extra: { variables: { "sales_contract.present?" => sales_contract.present?, "sales_contract.id" => sales_contract&.id, "salescontract_number" => payment_detail["salescontract_number"] } })
            logger.evaluate_condition(:advance_payment_eligibility, name: "user_company_present", actual: user_company.present?, expected: true, description: "User must have a company.", extra: { variables: { "user.company" => user_company&.id } })
            logger.evaluate_min_condition(:advance_payment_eligibility, name: "balance_advance_payment_positive", actual: balance_advance_payment.to_f, min: 0.01, description: "Outstanding amount must be positive.")
            logger.doc[:condition_evaluations][:advance_payment_eligibility][:conditions].last[:variables] = { "balance_advance_payment" => balance_advance_payment }

            eligibility_met = sales_contract.present? && user_company.present? && balance_advance_payment.to_f > 0
            logger.finalize_group(:advance_payment_eligibility, triggered: eligibility_met)

            # === Branch: user_company gate ===
            has_user_company = user_company.present?
            logger.log_branch(path: "user_company_presence", condition_expression: "user_company.present?", result: has_user_company, branch_taken: has_user_company ? "send_notifications" : "skip_notifications", reason: has_user_company ? "User has a company — proceeding to send notifications" : "User has no company — notifications gated by user_company check would not fire", context: { user_id: user.id, user_company_id: user_company&.id })

            if (user_company)
              PushHelper.construct_conditional_push("AdvancePaymentDetailPush", "Push", "buyer", user, company_type, count_threshold, dynamic_vars)
              logger.log_notification(channel: "Push", template: "AdvancePaymentDetailPush", sent: true, dynamic_vars: dynamic_vars)
            else
              logger.log_notification(channel: "Push", template: "AdvancePaymentDetailPush", sent: false, reason: "user_company not present")
            end

            # if (user_company)
            #   # SmsHelper.construct_conditional_sms("AdvancePaymentDetailSms", "SMS", "buyer", user, company_type, count_threshold, dynamic_vars)
            # end
            logger.log_notification(channel: "SMS", template: "AdvancePaymentDetailSms", sent: false, reason: "Commented out in source", dynamic_vars: nil)

            if (user_company)
              whatsapp_dynamic_vars = [
                {
                  "type": "text",
                  "text": balance_advance_payment
                },
                {
                  "type": "text",
                  "text": sales_contract.contract_number
                },
                {
                  "type": "text",
                  "text": u_bid.bid_quantity
                },
                {
                  "type": "text",
                  "text": preference.name
                }
              ]
              button_1 = "advancepayment&transaction_id=#{sales_contract.transaction_id}&salescontract_id=#{sales_contract.id}&container_id=#{sales_contract.container_id}"
              button_2 = nil
              WhatsappHelper.construct_conditional_whatsapp("AdvancePaymentDetailWhatsapp", "Whatsapp", "buyer", user, company_type, count_threshold, whatsapp_dynamic_vars, button_1, button_2)
              logger.log_notification(channel: "Whatsapp", template: "AdvancePaymentDetailWhatsapp", sent: true, dynamic_vars: { whatsapp_dynamic_vars: whatsapp_dynamic_vars, button_1: button_1 })
            else
              logger.log_notification(channel: "Whatsapp", template: "AdvancePaymentDetailWhatsapp", sent: false, reason: "user_company not present")
            end

            if (user_company)
              EmailHelper.construct_conditional_email("AdvancePaymentDetailEmail", "Email", "buyer", user, company_type, count_threshold, dynamic_vars)
              logger.log_notification(channel: "Email", template: "AdvancePaymentDetailEmail", sent: true, dynamic_vars: dynamic_vars)

              EmailHelper.construct_conditional_inapp_email("AdvancePaymentDetailEmail", "Email", "buyer", user, company_type, count_threshold, dynamic_vars)
              logger.log_notification(channel: "InAppEmail", template: "AdvancePaymentDetailEmail", sent: true, dynamic_vars: dynamic_vars)
            else
              logger.log_notification(channel: "Email", template: "AdvancePaymentDetailEmail", sent: false, reason: "user_company not present")
              logger.log_notification(channel: "InAppEmail", template: "AdvancePaymentDetailEmail", sent: false, reason: "user_company not present")
            end

            logger.set_decision(
              pending_triggered: eligibility_met,
              reminder_triggered: false,
              summary: "AdvancePaymentDetail for sales_contract=#{sales_contract&.contract_number}, user_id=#{user.id}. eligibility_met=#{eligibility_met}, balance=#{balance_advance_payment}.",
              condition_variables: {
                "user.id" => user.id,
                "user_company.present?" => has_user_company,
                "company_type" => company_type,
                "sales_contract.id" => sales_contract&.id,
                "sales_contract.contract_number" => sales_contract&.contract_number,
                "balance_advance_payment" => balance_advance_payment,
                "bid_quantity" => u_bid.bid_quantity
              }
            )

            logger.save
          end
        end
      rescue Exception => e
        Rails.logger.info e.message

        logger = MongoNotificationLogger.new(
          notification_type: "AdvancePaymentDetail",
          meta: { user_id: user.id, user_name: user.name }
        )
        logger.log_api(step: "checkIfBuyerAdvancePending", method: "GET", endpoint: "/api_v4/checkIfBuyerAdvancePending", full_url: api_url, curl_command: curl_cmd, response_body: nil, status: "exception")
        logger.set_skipped("Exception raised during processing: #{e.class.name} - #{e.message}")
        logger.set_decision(pending_triggered: false, reminder_triggered: false, summary: "Exception: #{e.class.name} - #{e.message}")
        logger.save
      end

    end

  end
end
