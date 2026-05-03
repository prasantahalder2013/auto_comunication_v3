# Scenarios for All Notifications
# 1. FinalPaymentPriortoETAEmail, FinalPaymentPriortoETAPush, FinalPaymentPriortoETASMS, FinalPaymentPriortoETAWhatsApp
# Scenario: A buyer has a pending payment of $500, and the shipment is arriving in 2 days.
# Triggered Notifications:
# Email: "Your payment of $500 is due before the shipment arrives on 2025-05-02."
# Push: "Payment of $500 is due before your shipment arrives on 2025-05-02."
# SMS: "Reminder: $500 payment is due before shipment ETA: 2025-05-02."
# WhatsApp: "Pending payment: $500. Invoice: INV12345. ETA: 2025-05-02."

# 2. FinalPaymentAfterETAEmail, FinalPaymentAfterETAPush, FinalPaymentAfterETASMS, FinalPaymentAfterETAWhatsApp
# Scenario: A buyer has a pending payment of $1,000, and the shipment arrived 5 days ago.
# Triggered Notifications:
# Email: "Your payment of $1,000 is overdue. The shipment arrived on 2025-04-25."
# Push: "Payment of $1,000 is overdue. Shipment arrived on 2025-04-25."
# SMS: "Overdue payment: $1,000. Shipment ETA: 2025-04-25."
# WhatsApp: "Overdue payment: $1,000. Invoice: INV67890. Shipment ETA: 2025-04-25."

# 3. DetentionAndDemurrageEtaEmail, DetentionAndDemurrageEtaPush, DetentionAndDemurrageEtaSMS, DetentionAndDemurrageEtaWhatsApp
# Scenario: A buyer has a pending payment of $2,000, and the shipment has been delayed for over 14 days.
# Triggered Notifications:
# Email: "Your payment of $2,000 is overdue. The shipment has been delayed for over 14 days."
# Push: "Payment of $2,000 is overdue. Shipment delayed for over 14 days."
# SMS: "Overdue payment: $2,000. Shipment delayed for 14+ days."
# WhatsApp: "Overdue payment: $2,000. Invoice: INV34567. Shipment delayed for 14+ days."
# Summary Table

# Condition	Triggered Notifications
# Payment due before ETA (< 3 days)	FinalPaymentPriortoETAEmail, Push, SMS, WhatsApp
# Payment due after ETA (3-14 days)	FinalPaymentAfterETAEmail, Push, SMS, WhatsApp
# Payment due after ETA (> 14 days)	DetentionAndDemurrageEtaEmail, Push, SMS, WhatsApp


class Tm::FinalPaymentAndEtaCondition
  def self.perform
    puts "performing FinalPaymentAndEtaCondition Email,SMS,Push job."

    buyers = User.activated_buyers
    # buyers = User.find([55870]) # For testing purpose only


    # Get the entire list of sales banking data
    all_sales_banking_url = "#{Figaro.env.api_host}/api_v4/SalesBanking/sales_banking_invoice_payments"
    all_sales_banking_curl = "curl #{all_sales_banking_url}"
    resp = %x[curl #{Figaro.env.api_host}/api_v4/SalesBanking/sales_banking_invoice_payments]
    all_sales_banking_response = JSON.parse(resp)
    # --------------------------------------------------------------------------------------------------------------------------

    buyers.each do |user|
      next if user.token.length == 0

      Rails.logger.info "token:#{user.token}"
      Rails.logger.info "#{Figaro.env.api_host}/api_v4/transactions/showList"

      show_list_url = "#{Figaro.env.api_host}/api_v4/transactions/showList"
      show_list_curl = "curl -H \"token:#{user.token}\" #{show_list_url}"

      begin
        res = %x[curl -H "token:#{user.token}" #{Figaro.env.api_host}/api_v4/transactions/showList]
        response = JSON.parse(res)
        ongoing_transactions = []
        dynamic_vars_list = []
        dynamic_vars_list2 = []
        dynamic_vars_list3 = []
        user_company = user.company
        company_type = user_company.try(:bussiness_type)
        count_threshold = 100000000

        # === Branch: transaction_list presence ===
        has_body = response["body"].present?
        has_transaction_list = has_body && response["body"]["transaction_list"].present?

        unless has_transaction_list
          logger = MongoNotificationLogger.new(
            notification_type: "FinalPaymentAndEtaCondition",
            meta: { user_id: user.id, user_name: user.name, company_id: user_company&.id, company_type: company_type }
          )
          logger.log_api(step: "fetch_all_sales_banking", method: "GET", endpoint: "/api_v4/SalesBanking/sales_banking_invoice_payments", full_url: all_sales_banking_url, curl_command: all_sales_banking_curl, response_body: { items_count: all_sales_banking_response.size })
          logger.log_api(step: "fetch_transaction_list", method: "GET", endpoint: "/api_v4/transactions/showList", full_url: show_list_url, curl_command: show_list_curl, response_body: response, status: has_body ? "empty_list" : "no_body")
          logger.log_branch(path: "transaction_list_presence", condition_expression: "response['body'] && response['body']['transaction_list']", result: false, branch_taken: "skipped_user", reason: "API returned no transaction list", context: { has_body: has_body })
          logger.set_skipped("API returned no transaction list")
          logger.set_decision(pending_triggered: false, reminder_triggered: false, summary: "Skipped: no transaction list")
          logger.save
          next
        end

        transactions_list = response["body"]["transaction_list"]
        transactions_list.each do |transaction|
          if ((transaction['steps'].to_i > 0) && (transaction['steps'].to_i < 8))
            ongoing_transactions << transaction
          end
        end

        ongoing_transactions.each do |ongoing_transaction|
          # getting transaction detail
          show_txn_url = "#{Figaro.env.api_host}/api_v4/transactions/show/#{ongoing_transaction['transaction_id']}"
          show_txn_curl = "curl -H \"token:#{user.token}\" #{show_txn_url}"
          res = %x[curl -H "token:#{user.token}" #{Figaro.env.api_host}/api_v4/transactions/show/#{ongoing_transaction['transaction_id']}]
          response = JSON.parse(res)
          transaction_detail = response["body"]["transaction_details"]
          invoices = transaction_detail["invoices"] ? transaction_detail["invoices"] : []
          transaction_id = transaction_detail["transaction_id"]

          invoices.each do |invoice|
            begin
              # getting container detail
              invoice_id = invoice["id"]
              invoice_number = invoice["invoice_number"]
              invoice_date = invoice["invoice_date"]
              bl_number = invoice["bill_of_loading_number"]

              invoice_payment_url = "#{Figaro.env.api_host}/api_v4/SalesBanking/sales_banking_invoice_payments/#{invoice_id}"
              invoice_payment_curl = "curl -H \"token:#{user.token}\" #{invoice_payment_url}"
              res = %x[curl -H "token:#{user.token}" #{Figaro.env.api_host}/api_v4/SalesBanking/sales_banking_invoice_payments/#{invoice_id}]
              response = JSON.parse(res)[0]
              shipping = Shipping.find_by(invoice_id: invoice_id)
              Rails.logger.info response
              Rails.logger.info response["contract_number"]
              sales_contract = SalesContract.find_by(contract_number: response["contract_number"])
              payment_required = response["required"]
              payment_received = response["payment_received"]
              payment_received_difference = response["balance"]
              container = response["containers"][0]["container_number"]
              container_id = response["containers"][0]["id"]

              product = response["products"][0]["sub_category"]
              actual_weight = (response["products"].map {|p| p["quantity"]}).sum

              selected_data = all_sales_banking_response.select{|hash| hash["contract_number"] == sales_contract.try(:contract_number)}
              total_balance_pending_for_sales_contract = (selected_data.map {|s| s["balance"]}).sum

              date_of_arrival = shipping&.date_of_arrival
              days_since_arrival = (Date.today - date_of_arrival).to_i
              days_until_arrival = (date_of_arrival - Date.today).to_i
              shipping_eta_less_than_three_days = (1..3).cover?(days_until_arrival)   # 1-3 days until arrival
              shipping_eta_over_till_fourteen_days = days_since_arrival == 0  # 0th day only
              shipping_eta_over_fourteen_days = days_since_arrival > 14            # Over 14 days until arrival

              # === Per-invoice logger ===
              logger = MongoNotificationLogger.new(
                notification_type: "FinalPaymentAndEtaCondition",
                meta: {
                  user_id: user.id,
                  user_name: user.name,
                  company_id: user_company&.id,
                  company_name: user_company&.name,
                  company_type: company_type,
                  sales_contract_number: response["contract_number"],
                  transaction_id: transaction_id,
                  invoice_id: invoice_id,
                  invoice_number: invoice_number,
                  bl_number: bl_number,
                  container_id: container_id,
                  container_number: container
                }
              )

              logger.log_api(step: "fetch_all_sales_banking", method: "GET", endpoint: "/api_v4/SalesBanking/sales_banking_invoice_payments", full_url: all_sales_banking_url, curl_command: all_sales_banking_curl, response_body: { items_count: all_sales_banking_response.size })
              logger.log_api(step: "fetch_transaction_list", method: "GET", endpoint: "/api_v4/transactions/showList", full_url: show_list_url, curl_command: show_list_curl, response_body: { transaction_count: transactions_list.size })
              logger.log_api(step: "fetch_transaction_detail", method: "GET", endpoint: "/api_v4/transactions/show/#{ongoing_transaction['transaction_id']}", full_url: show_txn_url, curl_command: show_txn_curl, response_body: { invoices_count: invoices.size })
              logger.log_api(step: "fetch_invoice_payment", method: "GET", endpoint: "/api_v4/SalesBanking/sales_banking_invoice_payments/#{invoice_id}", full_url: invoice_payment_url, curl_command: invoice_payment_curl, response_body: response)

              logger.log_data_extraction(source: "invoice", field: "id", value: invoice_id)
              logger.log_data_extraction(source: "invoice", field: "invoice_number", value: invoice_number)
              logger.log_data_extraction(source: "invoice", field: "invoice_date", value: invoice_date)
              logger.log_data_extraction(source: "invoice", field: "bill_of_loading_number", value: bl_number)
              logger.log_data_extraction(source: "response", field: "contract_number", value: response["contract_number"])
              logger.log_data_extraction(source: "response", field: "required", value: payment_required)
              logger.log_data_extraction(source: "response", field: "payment_received", value: payment_received)
              logger.log_data_extraction(source: "response", field: "balance", value: payment_received_difference)
              logger.log_data_extraction(source: "response.containers[0]", field: "container_number", value: container)
              logger.log_data_extraction(source: "response.containers[0]", field: "id", value: container_id)
              logger.log_data_extraction(source: "response.products[0]", field: "sub_category", value: product)
              logger.log_data_extraction(source: "computed", field: "actual_weight", value: actual_weight, description: "Sum of products[*].quantity")
              logger.log_data_extraction(source: "SalesContract.find_by", field: "contract_number", value: sales_contract&.contract_number, description: "#{sales_contract ? 'FOUND' : 'NOT FOUND'}")
              logger.log_data_extraction(source: "Shipping.find_by(invoice_id)", field: "shipping", value: shipping&.attributes, description: "#{shipping ? 'FOUND' : 'NOT FOUND'}")
              logger.log_data_extraction(source: "shipping", field: "date_of_arrival", value: date_of_arrival)

              logger.log_data_extraction(source: "computed", field: "days_since_arrival", value: days_since_arrival, description: "Date.today - date_of_arrival")
              logger.log_data_extraction(source: "computed", field: "days_until_arrival", value: days_until_arrival, description: "date_of_arrival - Date.today")
              logger.log_data_extraction(source: "computed", field: "total_balance_pending_for_sales_contract", value: total_balance_pending_for_sales_contract, description: "Sum of balances for the sales_contract across selected_data")

              logger.set_computed(:payment_required, payment_required)
              logger.set_computed(:payment_received, payment_received)
              logger.set_computed(:payment_received_difference, payment_received_difference)
              logger.set_computed(:total_balance_pending_for_sales_contract, total_balance_pending_for_sales_contract)
              logger.set_computed(:date_of_arrival, date_of_arrival)
              logger.set_computed(:days_since_arrival, days_since_arrival)
              logger.set_computed(:days_until_arrival, days_until_arrival)
              logger.set_computed(:shipping_eta_less_than_three_days, shipping_eta_less_than_three_days)
              logger.set_computed(:shipping_eta_over_till_fourteen_days, shipping_eta_over_till_fourteen_days)
              logger.set_computed(:shipping_eta_over_fourteen_days, shipping_eta_over_fourteen_days)

              Rails.logger.info "===================================================================================="
              Rails.logger.info response
              Rails.logger.info "payment_required: #{payment_required}"
              Rails.logger.info "payment_received: #{payment_received}"
              Rails.logger.info "payment_received_difference: #{payment_received_difference}"
              Rails.logger.info "total_balance_pending_for_sales_contract: #{total_balance_pending_for_sales_contract}"
              Rails.logger.info "===================================================================================="

              # === First Condition: Prior to ETA (1-3 days until arrival) ===
              Rails.logger.info "First Condition====================================================================="
              Rails.logger.info "sales_contract: #{sales_contract}"
              Rails.logger.info "days_since_arrival: #{days_since_arrival}"
              Rails.logger.info "(payment_received_difference >= 100): #{payment_received_difference >= 100}"
              Rails.logger.info "date_of_arrival: #{date_of_arrival}"
              Rails.logger.info "days_until_arrival: #{days_until_arrival}"
              Rails.logger.info "shipping_eta_less_than_three_days: #{shipping_eta_less_than_three_days}"
              Rails.logger.info "total_balance_pending_for_sales_contract: #{total_balance_pending_for_sales_contract}"
              Rails.logger.info "===================================================================================="

              logger.evaluate_condition(:final_payment_prior_to_eta, name: "sales_contract_exists", actual: sales_contract.present?, expected: true, description: "SalesContract must exist.", extra: { variables: { "response['contract_number']" => response["contract_number"] } })
              logger.evaluate_min_condition(:final_payment_prior_to_eta, name: "balance_at_least_100", actual: payment_received_difference, min: 100, description: "Outstanding balance must be >= 100.")
              logger.doc[:condition_evaluations][:final_payment_prior_to_eta][:conditions].last[:variables] = { "payment_received_difference" => payment_received_difference }
              logger.evaluate_condition(:final_payment_prior_to_eta, name: "shipping_eta_less_than_three_days", actual: shipping_eta_less_than_three_days, expected: true, description: "ETA must be 1-3 days away.", extra: { variables: { "days_until_arrival" => days_until_arrival, "(1..3).cover?" => shipping_eta_less_than_three_days } })
              logger.evaluate_min_condition(:final_payment_prior_to_eta, name: "total_balance_positive", actual: total_balance_pending_for_sales_contract.to_f, min: 0.01, description: "Total balance pending across contract must be > 0.")
              logger.doc[:condition_evaluations][:final_payment_prior_to_eta][:conditions].last[:variables] = { "total_balance_pending_for_sales_contract" => total_balance_pending_for_sales_contract }

              prior_eta_match = sales_contract && (payment_received_difference >= 100) && shipping_eta_less_than_three_days && total_balance_pending_for_sales_contract > 0

              if sales_contract && (payment_received_difference >= 100) && shipping_eta_less_than_three_days
                u_bid = sales_contract.user_bid
                preference = sales_contract.preference

                if total_balance_pending_for_sales_contract > 0
                  dynamic_vars = {
                    'qty' => u_bid.bid_quantity,
                    'product' => preference.name,
                    'purchase_date' => sales_contract.modified.strftime("%d %B, %Y"),
                    'sales_contract_number' => sales_contract.contract_number,
                    'container_number' => container,
                    'eta_date' => shipping.date_of_arrival,
                    'amount' => total_balance_pending_for_sales_contract,
                    'invoice_number' => invoice_number,
                    'invoice_date' => invoice_date,
                    'bl_number' => bl_number,
                    'product' => product,
                    'actual_weight' => actual_weight,
                    'invoice_id' => invoice_id,
                    'container_id' => container_id,
                    'transaction_id' => transaction_id
                  }
                  dynamic_vars_list << dynamic_vars
                  logger.set_computed(:dynamic_vars_prior_eta, dynamic_vars)
                end
              end

              logger.finalize_group(:final_payment_prior_to_eta, triggered: prior_eta_match)

              # === Second Condition: After ETA, day 0 only ===
              Rails.logger.info "Second Condition===================================================================="
              Rails.logger.info sales_contract
              Rails.logger.info (payment_received_difference >= 100)
              Rails.logger.info shipping_eta_over_till_fourteen_days
              Rails.logger.info total_balance_pending_for_sales_contract
              Rails.logger.info "===================================================================================="

              logger.evaluate_condition(:final_payment_after_eta, name: "sales_contract_exists", actual: sales_contract.present?, expected: true, description: "SalesContract must exist.")
              logger.evaluate_min_condition(:final_payment_after_eta, name: "balance_at_least_100", actual: payment_received_difference, min: 100, description: "Outstanding balance must be >= 100.")
              logger.doc[:condition_evaluations][:final_payment_after_eta][:conditions].last[:variables] = { "payment_received_difference" => payment_received_difference }
              logger.evaluate_condition(:final_payment_after_eta, name: "eta_arrived_today", actual: shipping_eta_over_till_fourteen_days, expected: true, description: "ETA must be today (days_since_arrival == 0).", extra: { variables: { "days_since_arrival" => days_since_arrival } })
              logger.evaluate_min_condition(:final_payment_after_eta, name: "total_balance_positive", actual: total_balance_pending_for_sales_contract.to_f, min: 0.01, description: "Total balance must be > 0.")
              logger.doc[:condition_evaluations][:final_payment_after_eta][:conditions].last[:variables] = { "total_balance_pending_for_sales_contract" => total_balance_pending_for_sales_contract }

              after_eta_match = sales_contract && (payment_received_difference >= 100) && shipping_eta_over_till_fourteen_days && total_balance_pending_for_sales_contract > 0

              if sales_contract && (payment_received_difference >= 100) && shipping_eta_over_till_fourteen_days
                u_bid = sales_contract.user_bid
                preference = sales_contract.preference

                if total_balance_pending_for_sales_contract > 0
                  dynamic_vars = {
                    'qty' => u_bid.bid_quantity,
                    'product' => preference.name,
                    'purchase_date' => sales_contract.modified.strftime("%d %B, %Y"),
                    'sales_contract_number' => sales_contract.contract_number,
                    'container_number' => container,
                    'eta_date' => shipping.date_of_arrival,
                    'amount' => total_balance_pending_for_sales_contract,
                    'invoice_number' => invoice_number,
                    'invoice_date' => invoice_date,
                    'bl_number' => bl_number,
                    'product' => product,
                    'actual_weight' => actual_weight,
                    'invoice_id' => invoice_id,
                    'container_id' => container_id,
                    'transaction_id' => transaction_id
                  }
                  dynamic_vars_list2 << dynamic_vars
                  logger.set_computed(:dynamic_vars_after_eta, dynamic_vars)
                end
              end

              logger.finalize_group(:final_payment_after_eta, triggered: after_eta_match)

              # === Third Condition: Detention/demurrage (over 14 days since arrival) ===
              Rails.logger.info "Third Condition===================================================================="
              Rails.logger.info sales_contract
              Rails.logger.info (payment_received_difference >= 100)
              Rails.logger.info shipping_eta_over_fourteen_days
              Rails.logger.info total_balance_pending_for_sales_contract
              Rails.logger.info "===================================================================================="

              logger.evaluate_condition(:detention_and_demurrage_eta, name: "sales_contract_exists", actual: sales_contract.present?, expected: true, description: "SalesContract must exist.")
              logger.evaluate_min_condition(:detention_and_demurrage_eta, name: "balance_at_least_100", actual: payment_received_difference, min: 100, description: "Outstanding balance must be >= 100.")
              logger.doc[:condition_evaluations][:detention_and_demurrage_eta][:conditions].last[:variables] = { "payment_received_difference" => payment_received_difference }
              logger.evaluate_min_condition(:detention_and_demurrage_eta, name: "days_since_arrival_over_14", actual: days_since_arrival, min: 15, description: "Must be at least 15 days since arrival.")
              logger.doc[:condition_evaluations][:detention_and_demurrage_eta][:conditions].last[:variables] = { "days_since_arrival" => days_since_arrival, "shipping_eta_over_fourteen_days" => shipping_eta_over_fourteen_days }
              logger.evaluate_min_condition(:detention_and_demurrage_eta, name: "total_balance_positive", actual: total_balance_pending_for_sales_contract.to_f, min: 0.01, description: "Total balance must be > 0.")
              logger.doc[:condition_evaluations][:detention_and_demurrage_eta][:conditions].last[:variables] = { "total_balance_pending_for_sales_contract" => total_balance_pending_for_sales_contract }

              detention_match = sales_contract && (payment_received_difference >= 100) && shipping_eta_over_fourteen_days && total_balance_pending_for_sales_contract > 0

              if sales_contract && (payment_received_difference >= 100) && shipping_eta_over_fourteen_days
                u_bid = sales_contract.user_bid
                preference = sales_contract.preference

                if total_balance_pending_for_sales_contract > 0
                  dynamic_vars = {
                    'qty' => u_bid.bid_quantity,
                    'product' => preference.name,
                    'purchase_date' => sales_contract.modified.strftime("%d %B, %Y"),
                    'sales_contract_number' => sales_contract.contract_number,
                    'container_number' => container,
                    'eta_date' => shipping.date_of_arrival,
                    'amount' => total_balance_pending_for_sales_contract,
                    'invoice_number' => invoice_number,
                    'invoice_date' => invoice_date,
                    'bl_number' => bl_number,
                    'product' => product,
                    'actual_weight' => actual_weight,
                    'invoice_id' => invoice_id,
                    'container_id' => container_id,
                    'transaction_id' => transaction_id
                  }
                  dynamic_vars_list3 << dynamic_vars
                  logger.set_computed(:dynamic_vars_detention, dynamic_vars)
                end
              end

              logger.finalize_group(:detention_and_demurrage_eta, triggered: detention_match)

              # === Decision summary ===
              triggered_groups = []
              triggered_groups << "FinalPaymentPriorToETA" if prior_eta_match
              triggered_groups << "FinalPaymentAfterETA" if after_eta_match
              triggered_groups << "DetentionAndDemurrageEta" if detention_match
              any_triggered = triggered_groups.any?

              logger.set_decision(
                pending_triggered: any_triggered,
                reminder_triggered: false,
                summary: any_triggered ? "Triggered: #{triggered_groups.join(', ')} for invoice=#{invoice_number}, sales_contract=#{response['contract_number']}" : "Not triggered for invoice=#{invoice_number}",
                condition_variables: {
                  "sales_contract.present?" => sales_contract.present?,
                  "payment_received_difference" => payment_received_difference,
                  "balance_>=_100" => payment_received_difference >= 100,
                  "days_until_arrival" => days_until_arrival,
                  "days_since_arrival" => days_since_arrival,
                  "shipping_eta_less_than_three_days" => shipping_eta_less_than_three_days,
                  "shipping_eta_over_till_fourteen_days" => shipping_eta_over_till_fourteen_days,
                  "shipping_eta_over_fourteen_days" => shipping_eta_over_fourteen_days,
                  "total_balance_pending_for_sales_contract" => total_balance_pending_for_sales_contract
                }
              )
              logger.save
            rescue Exception => e
              Rails.logger.info "Unable to execute the API calls. #{e.message}"
              logger = MongoNotificationLogger.new(
                notification_type: "FinalPaymentAndEtaCondition",
                meta: { user_id: user.id, user_name: user.name, invoice_id: invoice["id"] }
              )
              logger.set_skipped("Exception in invoice loop: #{e.class.name} - #{e.message}")
              logger.set_decision(pending_triggered: false, reminder_triggered: false, summary: "Exception: #{e.class.name} - #{e.message}")
              logger.save
            end
          end

        end

        Rails.logger.info "=============================================dynamic_vars_list==================================================="
        Rails.logger.info dynamic_vars_list
        Rails.logger.info "================================================================================================================="


        if dynamic_vars_list.size > 0
          dynamic_vars_list.each do |dynamic_vars_list_item|
            dispatch_logger = MongoNotificationLogger.new(
              notification_type: "FinalPaymentPriortoETA",
              meta: { user_id: user.id, user_name: user.name, company_id: user_company&.id, company_type: company_type, sales_contract_number: dynamic_vars_list_item['sales_contract_number'], invoice_number: dynamic_vars_list_item['invoice_number'], phase: "dispatch" }
            )
            dispatch_logger.set_computed(:dynamic_vars, dynamic_vars_list_item)
            has_user_company = user_company.present?
            dispatch_logger.log_branch(path: "user_company_presence", condition_expression: "user_company.present?", result: has_user_company, branch_taken: has_user_company ? "send" : "skip", reason: has_user_company ? "User has company" : "No company")

            if (user_company)
              EmailHelper.construct_conditional_email("FinalPaymentPriortoETAEmail", "Email", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "eta_date_list" => [dynamic_vars_list_item]})
              dispatch_logger.log_notification(channel: "Email", template: "FinalPaymentPriortoETAEmail", sent: true, dynamic_vars: dynamic_vars_list_item)
              EmailHelper.construct_conditional_inapp_email("FinalPaymentPriortoETAEmail", "Email", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "eta_date_list" => [dynamic_vars_list_item]})
              dispatch_logger.log_notification(channel: "InAppEmail", template: "FinalPaymentPriortoETAEmail", sent: true, dynamic_vars: dynamic_vars_list_item)
            end

            if (user_company)
              PushHelper.construct_conditional_push("FinalPaymentPriortoETAPush", "Push", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "eta_date_list" => [dynamic_vars_list_item]})
              dispatch_logger.log_notification(channel: "Push", template: "FinalPaymentPriortoETAPush", sent: true, dynamic_vars: dynamic_vars_list_item)
            end

            if (user_company)
              # # SmsHelper.construct_conditional_sms("FinalPaymentPriortoETASms", "SMS", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "eta_date_list" => [dynamic_vars_list_item]})
              dispatch_logger.log_notification(channel: "SMS", template: "FinalPaymentPriortoETASms", sent: false, reason: "Commented out in source")

              whatsapp_dynamic_vars = [
                {
                  "type": "text",
                  "text": (dynamic_vars_list_item["amount"] || dynamic_vars_list_item[:amount])
                },
                {
                  "type": "text",
                  "text": (dynamic_vars_list_item["invoice_number"] || dynamic_vars_list_item[:invoice_number])
                },
                {
                  "type": "text",
                  "text": (dynamic_vars_list_item["bl_number"] || dynamic_vars_list_item[:bl_number])
                },
                {
                  "type": "text",
                  "text": (dynamic_vars_list_item["eta_date"] || dynamic_vars_list_item[:eta_date])
                },
                {
                  "type": "text",
                  "text": (dynamic_vars_list_item["product"] || dynamic_vars_list_item[:product])
                },
                {
                  "type": "text",
                  "text": (dynamic_vars_list_item["actual_weight"] || dynamic_vars_list_item[:actual_weight])
                }
              ]
              button_1 = "finalpayment&invoice_id=#{dynamic_vars_list_item['invoice_id']}&container_id=#{dynamic_vars_list_item['container_id']}&transaction_id=#{dynamic_vars_list_item['transaction_id']}"
              button_2 = nil
              WhatsappHelper.construct_conditional_whatsapp("FinalPaymentPriortoETAWhatsapp", "Whatsapp", "buyer", user, company_type, count_threshold, whatsapp_dynamic_vars, button_1, button_2)
              dispatch_logger.log_notification(channel: "Whatsapp", template: "FinalPaymentPriortoETAWhatsapp", sent: true, dynamic_vars: { whatsapp_dynamic_vars: whatsapp_dynamic_vars, button_1: button_1 })
            end

            dispatch_logger.set_decision(pending_triggered: has_user_company, reminder_triggered: false, summary: "Dispatched FinalPaymentPriortoETA notifications for invoice=#{dynamic_vars_list_item['invoice_number']}")
            dispatch_logger.save
          end
        end

        Rails.logger.info "=============================================dynamic_vars_list==================================================="
        Rails.logger.info dynamic_vars_list2
        Rails.logger.info "================================================================================================================="

        if dynamic_vars_list2.size > 0
          dynamic_vars_list2.each do |dynamic_vars_list2_item|
            dispatch_logger = MongoNotificationLogger.new(
              notification_type: "FinalPaymentAfterETA",
              meta: { user_id: user.id, user_name: user.name, company_id: user_company&.id, company_type: company_type, sales_contract_number: dynamic_vars_list2_item['sales_contract_number'], invoice_number: dynamic_vars_list2_item['invoice_number'], phase: "dispatch" }
            )
            dispatch_logger.set_computed(:dynamic_vars, dynamic_vars_list2_item)
            has_user_company = user_company.present?
            dispatch_logger.log_branch(path: "user_company_presence", condition_expression: "user_company.present?", result: has_user_company, branch_taken: has_user_company ? "send" : "skip", reason: has_user_company ? "User has company" : "No company")

            if (user_company)
              EmailHelper.construct_conditional_email("FinalPaymentAfterETAEmail", "Email", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "eta_date_list" => [dynamic_vars_list2_item]})
              dispatch_logger.log_notification(channel: "Email", template: "FinalPaymentAfterETAEmail", sent: true, dynamic_vars: dynamic_vars_list2_item)
              EmailHelper.construct_conditional_inapp_email("FinalPaymentAfterETAEmail", "Email", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "eta_date_list" => [dynamic_vars_list2_item]})
              dispatch_logger.log_notification(channel: "InAppEmail", template: "FinalPaymentAfterETAEmail", sent: true, dynamic_vars: dynamic_vars_list2_item)
            end

            if (user_company)
              PushHelper.construct_conditional_push("FinalPaymentAfterETAPush", "Push", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "eta_date_list" => [dynamic_vars_list2_item]})
              dispatch_logger.log_notification(channel: "Push", template: "FinalPaymentAfterETAPush", sent: true, dynamic_vars: dynamic_vars_list2_item)
            end

            if (user_company)
              # # SmsHelper.construct_conditional_sms("FinalPaymentAfterETASms", "SMS", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "eta_date_list" => [dynamic_vars_list2_item]})
              dispatch_logger.log_notification(channel: "SMS", template: "FinalPaymentAfterETASms", sent: false, reason: "Commented out in source")

              whatsapp_dynamic_vars = [
                {
                  "type": "text",
                  "text": (dynamic_vars_list2_item["amount"] || dynamic_vars_list2_item[:amount])
                },
                {
                  "type": "text",
                  "text": (dynamic_vars_list2_item["invoice_number"] || dynamic_vars_list2_item[:invoice_number])
                },
                {
                  "type": "text",
                  "text": (dynamic_vars_list2_item["bl_number"] || dynamic_vars_list2_item[:bl_number])
                },
                {
                  "type": "text",
                  "text": (dynamic_vars_list2_item["eta_date"] || dynamic_vars_list2_item[:eta_date])
                },
                {
                  "type": "text",
                  "text": (dynamic_vars_list2_item["product"] || dynamic_vars_list2_item[:product])
                },
                {
                  "type": "text",
                  "text": (dynamic_vars_list2_item["actual_weight"] || dynamic_vars_list2_item[:actual_weight])
                }
              ]
              button_1 = "finalpayment&invoice_id=#{dynamic_vars_list2_item['invoice_id']}&container_id=#{dynamic_vars_list2_item['container_id']}&transaction_id=#{dynamic_vars_list2_item['transaction_id']}"
              button_2 = nil
              WhatsappHelper.construct_conditional_whatsapp("FinalPaymentAfterETAWhatsapp", "Whatsapp", "buyer", user, company_type, count_threshold, whatsapp_dynamic_vars, button_1, button_2)
              dispatch_logger.log_notification(channel: "Whatsapp", template: "FinalPaymentAfterETAWhatsapp", sent: true, dynamic_vars: { whatsapp_dynamic_vars: whatsapp_dynamic_vars, button_1: button_1 })
            end

            dispatch_logger.set_decision(pending_triggered: has_user_company, reminder_triggered: false, summary: "Dispatched FinalPaymentAfterETA notifications for invoice=#{dynamic_vars_list2_item['invoice_number']}")
            dispatch_logger.save
          end
        end

        Rails.logger.info "=============================================dynamic_vars_list==================================================="
        Rails.logger.info dynamic_vars_list3
        Rails.logger.info "================================================================================================================="

        if dynamic_vars_list3.size > 0
          dynamic_vars_list3.each do |dynamic_vars_list3_item|
            dispatch_logger = MongoNotificationLogger.new(
              notification_type: "DetentionAndDemurrageEta",
              meta: { user_id: user.id, user_name: user.name, company_id: user_company&.id, company_type: company_type, sales_contract_number: dynamic_vars_list3_item['sales_contract_number'], invoice_number: dynamic_vars_list3_item['invoice_number'], phase: "dispatch" }
            )
            dispatch_logger.set_computed(:dynamic_vars, dynamic_vars_list3_item)
            has_user_company = user_company.present?
            dispatch_logger.log_branch(path: "user_company_presence", condition_expression: "user_company.present?", result: has_user_company, branch_taken: has_user_company ? "send" : "skip", reason: has_user_company ? "User has company" : "No company")

            if (user_company)
              EmailHelper.construct_conditional_email("DetentionAndDemurrageEtaEmail", "Email", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "eta_date_list" => [dynamic_vars_list3_item]})
              dispatch_logger.log_notification(channel: "Email", template: "DetentionAndDemurrageEtaEmail", sent: true, dynamic_vars: dynamic_vars_list3_item)
              EmailHelper.construct_conditional_inapp_email("DetentionAndDemurrageEtaEmail", "Email", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "eta_date_list" => [dynamic_vars_list3_item]})
              dispatch_logger.log_notification(channel: "InAppEmail", template: "DetentionAndDemurrageEtaEmail", sent: true, dynamic_vars: dynamic_vars_list3_item)
            end

            if (user_company)
              PushHelper.construct_conditional_push("DetentionAndDemurrageEtaPush", "Push", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "eta_date_list" => [dynamic_vars_list3_item]})
              dispatch_logger.log_notification(channel: "Push", template: "DetentionAndDemurrageEtaPush", sent: true, dynamic_vars: dynamic_vars_list3_item)
            end

            if (user_company)
              # # SmsHelper.construct_conditional_sms("DetentionAndDemurrageEtaSms", "SMS", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "eta_date_list" => [dynamic_vars_list3_item]})
              dispatch_logger.log_notification(channel: "SMS", template: "DetentionAndDemurrageEtaSms", sent: false, reason: "Commented out in source")

              whatsapp_dynamic_vars = [
                {
                  "type": "text",
                  "text": (dynamic_vars_list3_item["amount"] || dynamic_vars_list3_item[:amount])
                },
                {
                  "type": "text",
                  "text": (dynamic_vars_list3_item["invoice_number"] || dynamic_vars_list3_item[:invoice_number])
                },
                {
                  "type": "text",
                  "text": (dynamic_vars_list3_item["bl_number"] || dynamic_vars_list3_item[:bl_number])
                },
                {
                  "type": "text",
                  "text": (dynamic_vars_list3_item["eta_date"] || dynamic_vars_list3_item[:eta_date])
                },
                {
                  "type": "text",
                  "text": (dynamic_vars_list3_item["product"] || dynamic_vars_list3_item[:product])
                },
                {
                  "type": "text",
                  "text": (dynamic_vars_list3_item["actual_weight"] || dynamic_vars_list3_item[:actual_weight])
                }
              ]
              button_1 = "finalpayment&invoice_id=#{dynamic_vars_list3_item['invoice_id']}&container_id=#{dynamic_vars_list3_item['container_id']}&transaction_id=#{dynamic_vars_list3_item['transaction_id']}"
              button_2 = nil
              WhatsappHelper.construct_conditional_whatsapp("DetentionAndDemurrageEtaWhatsapp", "Whatsapp", "buyer", user, company_type, count_threshold, whatsapp_dynamic_vars, button_1, button_2)
              dispatch_logger.log_notification(channel: "Whatsapp", template: "DetentionAndDemurrageEtaWhatsapp", sent: true, dynamic_vars: { whatsapp_dynamic_vars: whatsapp_dynamic_vars, button_1: button_1 })
            end

            dispatch_logger.set_decision(pending_triggered: has_user_company, reminder_triggered: false, summary: "Dispatched DetentionAndDemurrageEta notifications for invoice=#{dynamic_vars_list3_item['invoice_number']}")
            dispatch_logger.save
          end
        end
      rescue Exception => e
        Rails.logger.info "Unable to execute the API calls. #{e.message}"
        logger = MongoNotificationLogger.new(
          notification_type: "FinalPaymentAndEtaCondition",
          meta: { user_id: user.id, user_name: user.name }
        )
        logger.log_api(step: "fetch_transaction_list", method: "GET", endpoint: "/api_v4/transactions/showList", full_url: show_list_url, curl_command: show_list_curl, response_body: nil, status: "exception")
        logger.set_skipped("Exception raised: #{e.class.name} - #{e.message}")
        logger.set_decision(pending_triggered: false, reminder_triggered: false, summary: "Exception: #{e.class.name} - #{e.message}")
        logger.save
      end
    end
  end
end
