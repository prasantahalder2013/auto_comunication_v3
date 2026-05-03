class Tm::CutoffDateUnavailable
  def self.perform
    puts "performing CutoffDateUnavailable Email,SMS,Push job."

    buyers = User.activated_buyers

    buyers.each do |user|
      # === Branch: token presence ===
      next if user.token.length == 0

      Rails.logger.info "token:#{user.token}"
      Rails.logger.info "#{Figaro.env.api_host}/api_v4/transactions/showList"

      show_list_url = "#{Figaro.env.api_host}/api_v4/transactions/showList"
      show_list_curl = "curl -H \"token:#{user.token}\" #{show_list_url}"

      begin
        res = %x[curl -H "token:#{user.token}" #{Figaro.env.api_host}/api_v4/transactions/showList]
        response = JSON.parse(res)
        ongoing_transactions = []
        cutoff_date_list = []
        user_company = user.company
        company_type = user_company.try(:bussiness_type)
        count_threshold = 100000000

        # === Branch: transaction_list presence ===
        has_body = response["body"].present?
        has_transaction_list = has_body && response["body"]["transaction_list"].present?

        unless has_transaction_list
          logger = MongoNotificationLogger.new(
            notification_type: "CutoffDateUnavailable",
            meta: {
              user_id: user.id,
              user_name: user.name,
              company_id: user_company&.id,
              company_name: user_company&.name,
              company_type: company_type
            }
          )
          logger.log_api(step: "fetch_transaction_list", method: "GET", endpoint: "/api_v4/transactions/showList", full_url: show_list_url, curl_command: show_list_curl, response_body: response, status: has_body ? "empty_list" : "no_body")
          logger.log_branch(path: "transaction_list_presence", condition_expression: "response['body'] && response['body']['transaction_list']", result: false, branch_taken: "skipped_user", reason: "API returned no transaction list", context: { has_body: has_body, has_transaction_list: has_transaction_list })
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
          Rails.logger.info "transaction_detail: #{transaction_detail}"

          # if containers not available itself
          if transaction_detail["containers"].empty?
            sales_contract = SalesContract.find_by(contract_number: transaction_detail["contract_number"])
            u_bid = sales_contract.user_bid
            days_since_bid = (Date.today - u_bid.created.to_date).to_i

            # === Per-no-container logger ===
            logger = MongoNotificationLogger.new(
              notification_type: "CutoffDateUnavailable",
              meta: {
                user_id: user.id,
                user_name: user.name,
                company_id: user_company&.id,
                company_name: user_company&.name,
                company_type: company_type,
                sales_contract_number: transaction_detail["contract_number"],
                transaction_id: ongoing_transaction['transaction_id'],
                branch: "no_containers"
              }
            )

            logger.log_api(step: "fetch_transaction_list", method: "GET", endpoint: "/api_v4/transactions/showList", full_url: show_list_url, curl_command: show_list_curl, response_body: { transaction_count: transactions_list.size })
            logger.log_api(step: "fetch_transaction_detail", method: "GET", endpoint: "/api_v4/transactions/show/#{ongoing_transaction['transaction_id']}", full_url: show_txn_url, curl_command: show_txn_curl, response_body: { containers_size: 0, contract_number: transaction_detail["contract_number"] })

            logger.log_branch(path: "containers_empty", condition_expression: "transaction_detail['containers'].empty?", result: true, branch_taken: "no_containers_branch", reason: "Transaction has no containers — checking sales contract level", context: { contract_number: transaction_detail["contract_number"] })

            logger.log_data_extraction(source: "transaction_detail", field: "contract_number", value: transaction_detail["contract_number"])
            logger.log_data_extraction(source: "SalesContract.find_by", field: "contract_number", value: sales_contract&.contract_number, description: "Looked up SalesContract — #{sales_contract ? 'FOUND' : 'NOT FOUND'}")
            logger.log_data_extraction(source: "sales_contract.user_bid", field: "created", value: u_bid.created)
            logger.log_data_extraction(source: "sales_contract.user_bid", field: "bid_quantity", value: u_bid.bid_quantity)

            Rails.logger.info "================================================================================="
            Rails.logger.info "u_bid: #{u_bid.attributes}"
            Rails.logger.info "================================================================================="

            logger.evaluate_condition(:cutoff_date_unavailable_no_containers, name: "sales_contract_exists", actual: sales_contract.present?, expected: true, description: "SalesContract must exist.", extra: { variables: { "transaction_detail.contract_number" => transaction_detail["contract_number"] } })
            logger.evaluate_min_condition(:cutoff_date_unavailable_no_containers, name: "bid_at_least_10_days_old", actual: days_since_bid, min: 10, description: "Bid must be at least 10 days old.")
            logger.doc[:condition_evaluations][:cutoff_date_unavailable_no_containers][:conditions].last[:variables] = { "u_bid.created" => u_bid.created.to_s, "Date.today" => Date.today.to_s, "days_since_bid" => days_since_bid }

            # If bid was brought 10 days back
            bid_age_match = u_bid.created.to_date+10.days <= Date.today
            no_container_eligible = sales_contract.present? && bid_age_match
            logger.finalize_group(:cutoff_date_unavailable_no_containers, triggered: no_container_eligible)

            if bid_age_match
              u_bid = sales_contract.user_bid
              preference = sales_contract.preference
              dynamic_vars = {
                'qty' => u_bid.bid_quantity,
                'product' => preference.name,
                'purchase_date' => sales_contract.modified.strftime("%d %B, %Y"),
                'sales_contract_number' => sales_contract.contract_number,
                'container_number' => "container",
                'cutoff_date' => nil
              }
              cutoff_date_list << dynamic_vars
              logger.set_computed(:dynamic_vars, dynamic_vars)
            end

            logger.set_decision(pending_triggered: no_container_eligible, reminder_triggered: false, summary: no_container_eligible ? "TRIGGERED — no containers, bid age >= 10 days" : "Not triggered (no containers branch)")
            logger.save
          end


          transaction_detail["containers"].each_with_index do |container, i|
            # getting container detail
            container_detail_url = "#{Figaro.env.api_host}/api_v4/transactions/getContainerDetails"
            container_detail_curl = "curl -H \"token:#{user.token}\" -X POST -d '{\"container_id\": #{container['container_id']}, \"transaction_id\": #{transaction_detail['transaction_id']}}' #{container_detail_url}"
            res = %x[curl -H "token:#{user.token}" -X POST -d '{"container_id": #{container['container_id']}, "transaction_id": #{transaction_detail['transaction_id']}}' #{Figaro.env.api_host}/api_v4/transactions/getContainerDetails]
            response = JSON.parse(res)
            container_detail = response["body"]["container_details"]
            invoice_id = container_detail['invoice_id']
            sales_contract = SalesContract.find_by(contract_number: container_detail["salescontract_number"])
            shipping = Shipping.find_by(invoice_id: invoice_id)
            container = "Container #{i+1}"

            # === Per-container logger ===
            logger = MongoNotificationLogger.new(
              notification_type: "CutoffDateUnavailable",
              meta: {
                user_id: user.id,
                user_name: user.name,
                company_id: user_company&.id,
                company_name: user_company&.name,
                company_type: company_type,
                sales_contract_number: container_detail["salescontract_number"],
                transaction_id: ongoing_transaction['transaction_id'],
                container_id: container_detail["container_id"],
                container_index: i + 1,
                total_containers_in_transaction: transaction_detail["containers"].size
              }
            )

            logger.log_api(step: "fetch_transaction_list", method: "GET", endpoint: "/api_v4/transactions/showList", full_url: show_list_url, curl_command: show_list_curl, response_body: { transaction_count: transactions_list.size })
            logger.log_api(step: "fetch_transaction_detail", method: "GET", endpoint: "/api_v4/transactions/show/#{ongoing_transaction['transaction_id']}", full_url: show_txn_url, curl_command: show_txn_curl, response_body: { containers_size: transaction_detail["containers"].size })
            logger.log_api(step: "fetch_container_detail", method: "POST", endpoint: "/api_v4/transactions/getContainerDetails", full_url: container_detail_url, curl_command: container_detail_curl, request_payload: { container_id: container['container_id'], transaction_id: transaction_detail['transaction_id'] }, response_body: response)

            logger.log_data_extraction(source: "container_detail", field: "container_id", value: container_detail["container_id"])
            logger.log_data_extraction(source: "container_detail", field: "invoice_id", value: invoice_id)
            logger.log_data_extraction(source: "container_detail", field: "salescontract_number", value: container_detail["salescontract_number"])
            logger.log_data_extraction(source: "container_detail", field: "isContractCancelled", value: container_detail["isContractCancelled"])
            logger.log_data_extraction(source: "SalesContract.find_by", field: "contract_number", value: sales_contract&.contract_number, description: "Lookup result: #{sales_contract ? 'FOUND' : 'NOT FOUND'}")
            logger.log_data_extraction(source: "Shipping.find_by(invoice_id)", field: "shipping", value: shipping&.attributes, description: "Lookup result: #{shipping ? 'FOUND' : 'NOT FOUND'}")
            logger.log_data_extraction(source: "shipping", field: "cut_off_date", value: shipping&.cut_off_date)
            logger.log_data_extraction(source: "shipping", field: "date_of_arrival", value: shipping&.date_of_arrival)
            logger.log_data_extraction(source: "shipping", field: "date_of_departure", value: shipping&.date_of_departure)

            Rails.logger.info "================================================================================="
            Rails.logger.info "sales_contract: #{sales_contract&.contract_number}"
            Rails.logger.info "shipping: #{shipping&.attributes}"
            Rails.logger.info "cut_off_date: #{shipping&.cut_off_date}"
            Rails.logger.info "date_of_arrival: #{shipping&.date_of_arrival}"
            Rails.logger.info "date_of_departure: #{shipping&.date_of_departure}"
            Rails.logger.info "invoice_id: #{invoice_id}"
            Rails.logger.info "================================================================================="

            logger.evaluate_condition(:cutoff_date_unavailable_eligibility, name: "sales_contract_exists", actual: sales_contract.present?, expected: true, description: "SalesContract must exist.", extra: { variables: { "container_detail['salescontract_number']" => container_detail["salescontract_number"] } })
            logger.evaluate_condition(:cutoff_date_unavailable_eligibility, name: "contract_not_cancelled", actual: !container_detail["isContractCancelled"], expected: true, description: "Contract must not be cancelled.", extra: { variables: { "container_detail['isContractCancelled']" => container_detail["isContractCancelled"] } })
            logger.evaluate_condition(:cutoff_date_unavailable_eligibility, name: "shipping_exists", actual: shipping.present?, expected: true, description: "Shipping record must exist.", extra: { variables: { "invoice_id" => invoice_id } })
            logger.evaluate_condition(:cutoff_date_unavailable_eligibility, name: "no_cut_off_date", actual: !shipping&.cut_off_date, expected: true, description: "Cut-off date must NOT be set (this is the unavailable case).", extra: { variables: { "shipping.cut_off_date" => shipping&.cut_off_date } })
            logger.evaluate_condition(:cutoff_date_unavailable_eligibility, name: "no_arrival_or_departure", actual: !(shipping&.date_of_arrival || shipping&.date_of_departure), expected: true, description: "No arrival or departure date.", extra: { variables: { "shipping.date_of_arrival" => shipping&.date_of_arrival, "shipping.date_of_departure" => shipping&.date_of_departure } })

            primary_match = sales_contract && !container_detail["isContractCancelled"] && shipping && !shipping.cut_off_date && !(shipping.date_of_arrival || shipping.date_of_departure)

            if primary_match
              u_bid = sales_contract.user_bid
              days_since_bid = (Date.today - u_bid.created.to_date).to_i

              Rails.logger.info "================================================================================="
              Rails.logger.info "u_bid: #{u_bid.attributes}"
              Rails.logger.info "================================================================================="

              logger.log_data_extraction(source: "sales_contract.user_bid", field: "created", value: u_bid.created)
              logger.log_data_extraction(source: "sales_contract.user_bid", field: "bid_quantity", value: u_bid.bid_quantity)

              logger.evaluate_min_condition(:cutoff_date_unavailable_eligibility, name: "bid_at_least_10_days_old", actual: days_since_bid, min: 10, description: "Bid must be at least 10 days old.")
              logger.doc[:condition_evaluations][:cutoff_date_unavailable_eligibility][:conditions].last[:variables] = { "u_bid.created" => u_bid.created.to_s, "Date.today" => Date.today.to_s, "days_since_bid" => days_since_bid }

              # If bid was brought 10 days back
              bid_age_match = u_bid.created.to_date+10.days <= Date.today
              eligibility_met = primary_match && bid_age_match

              if bid_age_match
                u_bid = sales_contract.user_bid
                preference = sales_contract.preference
                dynamic_vars = {
                  'qty' => u_bid.bid_quantity,
                  'product' => preference.name,
                  'purchase_date' => sales_contract.modified.strftime("%d %B, %Y"),
                  'sales_contract_number' => sales_contract.contract_number,
                  'container_number' => container,
                  'cutoff_date' => shipping.cut_off_date
                }
                cutoff_date_list << dynamic_vars
                logger.set_computed(:dynamic_vars, dynamic_vars)
              end

              logger.finalize_group(:cutoff_date_unavailable_eligibility, triggered: eligibility_met)
            else
              eligibility_met = false
              logger.finalize_group(:cutoff_date_unavailable_eligibility, triggered: false)
            end
            # end

            logger.set_decision(
              pending_triggered: eligibility_met,
              reminder_triggered: false,
              summary: eligibility_met ? "CutoffDateUnavailable TRIGGERED for #{container} of sales_contract=#{sales_contract&.contract_number}" : "Not triggered for #{container}",
              condition_variables: {
                "sales_contract.present?" => sales_contract.present?,
                "container_detail.isContractCancelled" => container_detail["isContractCancelled"],
                "shipping.present?" => shipping.present?,
                "shipping.cut_off_date" => shipping&.cut_off_date,
                "shipping.date_of_arrival" => shipping&.date_of_arrival,
                "shipping.date_of_departure" => shipping&.date_of_departure
              }
            )

            logger.save
          end
        end

        Rails.logger.info "=============================================cutoff_date_list=============================================="
        Rails.logger.info cutoff_date_list
        Rails.logger.info "================================================================================================================="

        if cutoff_date_list.size > 0
          cutoff_date_list.each do |cutoff_date_list_item|
            dispatch_logger = MongoNotificationLogger.new(
              notification_type: "CutoffDateUnavailable",
              meta: {
                user_id: user.id,
                user_name: user.name,
                company_id: user_company&.id,
                company_name: user_company&.name,
                company_type: company_type,
                sales_contract_number: cutoff_date_list_item['sales_contract_number'],
                container_number: cutoff_date_list_item['container_number'],
                phase: "dispatch"
              }
            )

            dispatch_logger.set_computed(:cutoff_date_list_item, cutoff_date_list_item)
            has_user_company = user_company.present?
            dispatch_logger.log_branch(path: "user_company_presence", condition_expression: "user_company.present?", result: has_user_company, branch_taken: has_user_company ? "send_notifications" : "skip_notifications", reason: has_user_company ? "User has company" : "No company", context: { user_id: user.id })

            # if (user_company)
            #   # SmsHelper.construct_conditional_sms("CutoffDateUnavailableSms", "SMS", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "cutoff_date_list" => [cutoff_date_list_item]})
            # end
            dispatch_logger.log_notification(channel: "SMS", template: "CutoffDateUnavailableSms", sent: false, reason: "Commented out in source")

            if (user_company)
              EmailHelper.construct_conditional_email("CutoffDateUnavailableEmail", "Email", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "cutoff_date_list" => [cutoff_date_list_item]})
              dispatch_logger.log_notification(channel: "Email", template: "CutoffDateUnavailableEmail", sent: true, dynamic_vars: cutoff_date_list_item)

              EmailHelper.construct_conditional_inapp_email("CutoffDateUnavailableEmail", "Email", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "cutoff_date_list" => [cutoff_date_list_item]})
              dispatch_logger.log_notification(channel: "InAppEmail", template: "CutoffDateUnavailableEmail", sent: true, dynamic_vars: cutoff_date_list_item)
            else
              dispatch_logger.log_notification(channel: "Email", template: "CutoffDateUnavailableEmail", sent: false, reason: "user_company not present")
              dispatch_logger.log_notification(channel: "InAppEmail", template: "CutoffDateUnavailableEmail", sent: false, reason: "user_company not present")
            end

            if (user_company)
              PushHelper.construct_conditional_push("CutoffDateUnavailablePush", "Push", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "cutoff_date_list" => [cutoff_date_list_item]})
              dispatch_logger.log_notification(channel: "Push", template: "CutoffDateUnavailablePush", sent: true, dynamic_vars: cutoff_date_list_item)
            else
              dispatch_logger.log_notification(channel: "Push", template: "CutoffDateUnavailablePush", sent: false, reason: "user_company not present")
            end

            dispatch_logger.set_decision(pending_triggered: has_user_company, reminder_triggered: false, summary: "Dispatched CutoffDateUnavailable notifications for sales_contract=#{cutoff_date_list_item['sales_contract_number']}, container=#{cutoff_date_list_item['container_number']}")
            dispatch_logger.save
          end
        end
      rescue Exception => e
        Rails.logger.info "Unable to execute the API calls."
        logger = MongoNotificationLogger.new(
          notification_type: "CutoffDateUnavailable",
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
