class Tm::CopyDocument
  # Curl with timeout to prevent hanging threads
  def self.safe_curl(cmd)
    `curl --max-time 30 --connect-timeout 10 -s #{cmd}`
  end

  # Parse JSON safely — returns nil instead of crashing on HTML/404 responses
  def self.safe_json_parse(raw, label = "")
    JSON.parse(raw)
  rescue JSON::ParserError => e
    Rails.logger.error "[JSON ERROR] #{label} — #{e.message}: #{raw.to_s[0..200]}"
    nil
  end

  def self.perform
    puts "performing CopyDocument Email,SMS,Push job."

    # buyers = User.activated_buyers
    buyers = User.where(id: [58137])

    buyers.each do |user|
      begin
        next if user.token.blank?

        Rails.logger.info "[USER] Processing user_id=#{user.id} | token=#{user.token}"

        transaction_list_url = "#{Figaro.env.api_host}/api_v4/transactions/showList"
        transaction_list_curl = "curl --max-time 30 --connect-timeout 10 -s -H \"token:#{user.token}\" #{transaction_list_url}"
        Rails.logger.info "[API] Fetching transaction list: #{transaction_list_url}"

        response_raw = safe_curl("-H \"token:#{user.token}\" #{transaction_list_url}")
        Rails.logger.info "[API RESPONSE] Transaction List: #{response_raw}"
        response = safe_json_parse(response_raw, "Transaction List")

        # === Branch: response parse success ===
        unless response
          logger = MongoNotificationLogger.new(
            notification_type: "CopyDocument",
            meta: { user_id: user.id, user_name: user.name }
          )
          logger.log_api(step: "fetch_transaction_list", method: "GET", endpoint: "/api_v4/transactions/showList", full_url: transaction_list_url, curl_command: transaction_list_curl, response_body: response_raw[0..500], status: "json_parse_failed")
          logger.log_branch(path: "transaction_list_parse", condition_expression: "safe_json_parse(response_raw) is not nil", result: false, branch_taken: "skipped_user", reason: "Failed to parse JSON response", context: { raw_preview: response_raw.to_s[0..200] })
          logger.set_skipped("Failed to parse JSON from transaction list endpoint")
          logger.set_decision(pending_triggered: false, reminder_triggered: false, summary: "Skipped: JSON parse failure")
          logger.save
          next
        end

        transactions = response.dig("body", "transaction_list") || []
        Rails.logger.info "[API] Total transactions fetched: #{transactions.size}"

        ongoing_transactions = transactions.select { |txn| (1..7).cover?(txn['steps'].to_i) }
        Rails.logger.info "[FILTER] Ongoing transactions count: #{ongoing_transactions.size}"

        copy_document_pendings = []
        user_company = user.company
        company_type = user_company&.bussiness_type
        count_threshold = 100_000_000

        ongoing_transactions.each do |txn|
          begin
            Rails.logger.info "[TRANSACTION] Processing transaction_id=#{txn['transaction_id']}"

            txn_detail_url = "#{Figaro.env.api_host}/api_v4/transactions/show/#{txn['transaction_id']}"
            txn_detail_curl = "curl --max-time 30 --connect-timeout 10 -s -H \"token:#{user.token}\" #{txn_detail_url}"
            transaction_detail_res = safe_curl("-H \"token:#{user.token}\" #{txn_detail_url}")
            Rails.logger.info "[API RESPONSE] Transaction Details: #{transaction_detail_res}"
            parsed_txn = safe_json_parse(transaction_detail_res, "Transaction Details")
            next unless parsed_txn
            transaction_detail = parsed_txn.dig("body", "transaction_details")
            next unless transaction_detail

            transaction_detail["containers"].each_with_index do |container, i|
              begin
                Rails.logger.info "[CONTAINER] Fetching details for container_id=#{container['container_id']}"

                container_detail_url = "#{Figaro.env.api_host}/api_v4/transactions/getContainerDetails"
                container_detail_curl = "curl --max-time 30 --connect-timeout 10 -s -H \"token:#{user.token}\" -X POST -d '{\"container_id\": #{container['container_id']}, \"transaction_id\": #{transaction_detail['transaction_id']}}' #{container_detail_url}"
                container_detail_res = safe_curl("-H \"token:#{user.token}\" -X POST -d '{\"container_id\": #{container['container_id']}, \"transaction_id\": #{transaction_detail['transaction_id']}}' #{container_detail_url}")
                Rails.logger.info "[API RESPONSE] Container Details: #{container_detail_res}"
                parsed_container = safe_json_parse(container_detail_res, "Container Details")
                next unless parsed_container
                container_detail = parsed_container.dig("body", "container_details")
                next unless container_detail

                copy_documents = {}
                # copy_document_for_draft_bill_loading = {}

                # === Per-container logger ===
                logger = MongoNotificationLogger.new(
                  notification_type: "CopyDocument",
                  meta: {
                    user_id: user.id,
                    user_name: user.name,
                    company_id: user_company&.id,
                    company_name: user_company&.name,
                    company_type: company_type,
                    sales_contract_number: container_detail["salescontract_number"],
                    transaction_id: txn['transaction_id'],
                    container_id: container_detail["container_id"],
                    container_index: i + 1,
                    total_transactions: transactions.size,
                    ongoing_transactions_count: ongoing_transactions.size,
                    total_containers_in_transaction: transaction_detail["containers"].size
                  }
                )

                logger.log_api(step: "fetch_transaction_list", method: "GET", endpoint: "/api_v4/transactions/showList", full_url: transaction_list_url, curl_command: transaction_list_curl, response_body: { transaction_count: transactions.size, ongoing_count: ongoing_transactions.size })
                logger.log_api(step: "fetch_transaction_detail", method: "GET", endpoint: "/api_v4/transactions/show/#{txn['transaction_id']}", full_url: txn_detail_url, curl_command: txn_detail_curl, response_body: { container_count: transaction_detail["containers"].size })
                logger.log_api(step: "fetch_container_detail", method: "POST", endpoint: "/api_v4/transactions/getContainerDetails", full_url: container_detail_url, curl_command: container_detail_curl, request_payload: { container_id: container['container_id'], transaction_id: transaction_detail['transaction_id'] }, response_body: parsed_container)

                logger.log_data_extraction(source: "container_detail", field: "container_id", value: container_detail["container_id"])
                logger.log_data_extraction(source: "container_detail", field: "copy_document_id", value: container_detail['copy_document_id'])
                logger.log_data_extraction(source: "container_detail", field: "invoice_id", value: container_detail['invoice_id'])
                logger.log_data_extraction(source: "container_detail", field: "salescontract_number", value: container_detail["salescontract_number"])
                logger.log_data_extraction(source: "container_detail", field: "isContractCancelled", value: container_detail["isContractCancelled"])
                logger.log_data_extraction(source: "container_detail", field: "payment_status", value: container_detail["payment_status"])

                # === Branch: copy_document_id presence ===
                copy_doc_id_present = container_detail['copy_document_id'].present?
                logger.log_branch(path: "copy_document_id_check", condition_expression: "container_detail['copy_document_id'].present?", result: copy_doc_id_present, branch_taken: copy_doc_id_present ? "fetch_copy_documents" : "skip_copy_documents", reason: copy_doc_id_present ? "copy_document_id present" : "copy_document_id is blank", context: { copy_document_id: container_detail['copy_document_id'] })

                if container_detail['copy_document_id'].present?
                  Rails.logger.info "[COPY DOCUMENT] Getting copy document with ID=#{container_detail['copy_document_id']}"
                  copy_doc_url = "#{Figaro.env.api_host}/api_v4/copyDocuments/show/#{container_detail['copy_document_id']}"
                  copy_doc_curl = "curl --max-time 30 --connect-timeout 10 -s -H \"token:#{user.token}\" #{copy_doc_url}"
                  copy_doc_response_raw = safe_curl("-H \"token:#{user.token}\" #{copy_doc_url}")
                  Rails.logger.info "[API RESPONSE] Copy Document Show: #{copy_doc_response_raw}"
                  copy_doc_response = safe_json_parse(copy_doc_response_raw, "Copy Document Show")

                  logger.log_api(step: "fetch_copy_documents", method: "GET", endpoint: "/api_v4/copyDocuments/show/#{container_detail['copy_document_id']}", full_url: copy_doc_url, curl_command: copy_doc_curl, response_body: copy_doc_response)

                  if copy_doc_response
                    copy_documents = copy_doc_response.dig("body", "copy_documents") || {}
                    # copy_document_for_draft_bill_loading = copy_documents["draft_bill_loading"] || {}
                  end
                else
                  logger.log_api(step: "fetch_copy_documents", method: "GET", endpoint: "N/A", full_url: nil, curl_command: nil, response_body: { reason: "copy_document_id is blank" }, status: "skipped")
                end

                Rails.logger.info "[ORIGINAL DOC] Downloading original bill lading files"
                original_doc_url = "#{Figaro.env.api_host}/api_v4/copyDocuments/downloadDocumentList/#{container_detail['invoice_id']}"
                original_doc_curl = "curl --max-time 30 --connect-timeout 10 -s -H \"token:#{user.token}\" #{original_doc_url}"
                original_docs_response_raw = safe_curl("-H \"token:#{user.token}\" #{original_doc_url}")
                Rails.logger.info "[API RESPONSE] Original Document List: #{original_docs_response_raw}"
                original_docs_response = safe_json_parse(original_docs_response_raw, "Original Document List")
                original_bill_lading_files = original_docs_response ? (original_docs_response.dig("body", "original_documents") || []).select { |doc| doc["category"] == "Original Bill Lading" }.map { |doc| doc["files"] }.flatten : []
                Rails.logger.info "[ORIGINAL DOC] Original Bill Lading file count: #{original_bill_lading_files.size}"

                logger.log_api(step: "fetch_original_documents", method: "GET", endpoint: "/api_v4/copyDocuments/downloadDocumentList/#{container_detail['invoice_id']}", full_url: original_doc_url, curl_command: original_doc_curl, response_body: original_docs_response)
                logger.log_data_extraction(source: "original_documents", field: "original_bill_lading_files", value: original_bill_lading_files.size, description: "Files matching category='Original Bill Lading'")

                Rails.logger.info "[COURIER] Fetching courier details for invoice_id=#{container_detail['invoice_id']}"
                courier_url = "#{Figaro.env.api_host}/api_v4/payment/showCourier/#{container_detail['invoice_id']}"
                courier_curl = "curl --max-time 30 --connect-timeout 10 -s -H \"token:#{user.token}\" #{courier_url}"
                courier_response_raw = safe_curl("-H \"token:#{user.token}\" #{courier_url}")
                Rails.logger.info "[API RESPONSE] Courier Info: #{courier_response_raw}"
                courier_response = safe_json_parse(courier_response_raw, "Courier Info")
                courier_number = courier_response&.dig("body", "courier_data", "courier_number")

                logger.log_api(step: "fetch_courier_info", method: "GET", endpoint: "/api_v4/payment/showCourier/#{container_detail['invoice_id']}", full_url: courier_url, curl_command: courier_curl, response_body: courier_response)
                logger.log_data_extraction(source: "courier_data", field: "courier_number", value: courier_number)

                statuses = %w[seas_sales_aggrement seas_invoices customer_letter shipping_line_letter draft_bill_loading psic insurance_copy].map do |doc_type|
                  files = copy_documents.dig(doc_type, "files") || []
                  files.empty? ? "no_file" : (copy_documents[doc_type]["status"] || "")
                end

                Rails.logger.info "[COPY DOC STATUS] #{statuses.inspect}"
                logger.set_computed(:copy_document_statuses, statuses)
                logger.set_computed(:original_bill_lading_files_count, original_bill_lading_files.size)
                logger.set_computed(:courier_number, courier_number)

                %w[seas_sales_aggrement seas_invoices customer_letter shipping_line_letter draft_bill_loading psic insurance_copy].each_with_index do |doc_type, idx|
                  files = copy_documents.dig(doc_type, "files") || []
                  status = files.empty? ? "no_file" : (copy_documents[doc_type]["status"] || "")
                  logger.log_data_extraction(source: "copy_documents", field: doc_type, value: { status: status, files_count: files.size, files_empty: files.empty? }, fallback_used: files.empty?, fallback_value: files.empty? ? "no_file" : nil, description: "Copy doc type '#{doc_type}'")
                end

                Rails.logger.info "[API] Fetching invoice details for invoice_id=#{container_detail['invoice_id']}"
                invoice_url = "#{Figaro.env.api_host}/api_v4/SalesBanking/sales_banking_invoice_payments/#{container_detail['invoice_id']}"
                invoice_curl = "curl --max-time 30 --connect-timeout 10 -s -H \"token:#{user.token}\" #{invoice_url}"
                invoice_detail_response = safe_curl("-H \"token:#{user.token}\" #{invoice_url}")
                Rails.logger.info "[API RESPONSE] Invoice Details: #{invoice_detail_response}"
                parsed_invoice = safe_json_parse(invoice_detail_response, "Invoice Details")

                logger.log_api(step: "fetch_invoice_details", method: "GET", endpoint: "/api_v4/SalesBanking/sales_banking_invoice_payments/#{container_detail['invoice_id']}", full_url: invoice_url, curl_command: invoice_curl, response_body: parsed_invoice)

                # === Branch: invoice payload presence ===
                invoice_present = parsed_invoice.is_a?(Array) && parsed_invoice[0]
                logger.log_branch(path: "invoice_payload_presence", condition_expression: "parsed_invoice.is_a?(Array) && parsed_invoice[0]", result: invoice_present.present?, branch_taken: invoice_present ? "use_invoice_data" : "skip_container", reason: invoice_present ? "Invoice data found" : "No invoice data — skipping container", context: { parsed_invoice_class: parsed_invoice.class.name })

                unless invoice_present
                  logger.set_skipped("No invoice payload returned by sales_banking_invoice_payments")
                  logger.set_decision(pending_triggered: false, reminder_triggered: false, summary: "Skipped container: no invoice data")
                  logger.save
                  next
                end

                invoice_detail = parsed_invoice[0]

                payment_received = invoice_detail["payment_received"]
                balance_amount = invoice_detail["balance"]
                payment_status = container_detail["payment_status"]
                final_payment_status = (balance_amount.zero? || balance_amount <= 100) ? "paid" : "pending"

                logger.log_data_extraction(source: "invoice_detail", field: "payment_received", value: payment_received)
                logger.log_data_extraction(source: "invoice_detail", field: "balance", value: balance_amount)
                logger.log_data_extraction(source: "computed", field: "final_payment_status", value: final_payment_status, description: "'paid' if balance <= 100 else 'pending'")

                logger.set_computed(:payment_received, payment_received)
                logger.set_computed(:balance_amount, balance_amount)
                logger.set_computed(:final_payment_status, final_payment_status)
                logger.set_computed(:payment_status, payment_status)

                Rails.logger.info <<~LOG
                  [VARIABLES]
                  payment_status=#{payment_status}
                  payment_received=#{payment_received}
                  balance_amount=#{balance_amount}
                  final_payment_status=#{final_payment_status}
                LOG

                # === Evaluate copy_document conditions ===
                logger.evaluate_condition(:copy_document_pending, name: "any_status_pending", actual: statuses.any?("pending"), expected: true, description: "At least one copy document must be 'pending'.", extra: { variables: { "statuses" => statuses, "any?('pending')" => statuses.any?("pending") } })
                logger.evaluate_condition(:copy_document_pending, name: "no_no_file", actual: !statuses.include?("no_file"), expected: true, description: "No copy document type may be missing files.", extra: { variables: { "statuses" => statuses, "include?('no_file')" => statuses.include?("no_file") } })
                logger.evaluate_condition(:copy_document_pending, name: "no_reported", actual: !statuses.include?("reported"), expected: true, description: "No copy document is in 'reported' state.", extra: { variables: { "statuses" => statuses, "include?('reported')" => statuses.include?("reported") } })
                logger.evaluate_condition(:copy_document_pending, name: "contract_not_cancelled", actual: !container_detail["isContractCancelled"], expected: true, description: "Contract not cancelled.", extra: { variables: { "isContractCancelled" => container_detail["isContractCancelled"] } })
                logger.evaluate_condition(:copy_document_pending, name: "courier_number_blank", actual: courier_number.blank?, expected: true, description: "No courier dispatched yet.", extra: { variables: { "courier_number" => courier_number } })
                logger.evaluate_condition(:copy_document_pending, name: "final_payment_pending", actual: final_payment_status, expected: "pending", description: "Final payment must be still pending.", extra: { variables: { "balance_amount" => balance_amount, "final_payment_status" => final_payment_status } })

                eligibility_met = statuses.any?("pending") && !statuses.include?("no_file") && !statuses.include?("reported") && !container_detail["isContractCancelled"] && courier_number.blank? && (final_payment_status == "pending")

                if eligibility_met
                  sales_contract = SalesContract.find_by(contract_number: container_detail["salescontract_number"])
                  logger.evaluate_condition(:copy_document_pending, name: "sales_contract_exists", actual: sales_contract.present?, expected: true, description: "SalesContract must be found.", extra: { variables: { "container_detail['salescontract_number']" => container_detail["salescontract_number"] } })

                  if sales_contract
                    Rails.logger.info "[MATCHED] Found eligible Sales Contract: #{sales_contract.contract_number}"
                    u_bid = sales_contract.user_bid
                    preference = sales_contract.preference

                    logger.log_data_extraction(source: "SalesContract.find_by", field: "id", value: sales_contract.id, description: "Found eligible sales_contract")
                    logger.log_data_extraction(source: "sales_contract.user_bid", field: "bid_quantity", value: u_bid.bid_quantity)
                    logger.log_data_extraction(source: "sales_contract.preference", field: "name", value: preference.name)

                    pending_entry = {
                      'qty' => u_bid.bid_quantity,
                      'product' => preference.name,
                      'purchase_date' => sales_contract.modified.strftime("%d %B, %Y"),
                      'sales_contract_number' => sales_contract.contract_number,
                      'container_number' => "Container #{i + 1}",
                      'copy_document_id' => copy_documents["id"],
                      'invoice_id' => container_detail["invoice_id"]
                    }
                    copy_document_pendings << pending_entry
                    logger.set_computed(:pending_entry, pending_entry)

                    logger.finalize_group(:copy_document_pending, triggered: true)
                  else
                    Rails.logger.warn "[MISSING] Sales Contract not found for #{container_detail["salescontract_number"]}"
                    logger.finalize_group(:copy_document_pending, triggered: false)
                  end
                else
                  logger.finalize_group(:copy_document_pending, triggered: false)
                end

                logger.set_decision(
                  pending_triggered: eligibility_met,
                  reminder_triggered: false,
                  summary: eligibility_met ? "CopyDocument TRIGGERED — pending state met for Container #{i+1}" : "Not triggered for Container #{i+1}",
                  condition_variables: {
                    "statuses" => statuses,
                    "courier_number" => courier_number,
                    "isContractCancelled" => container_detail["isContractCancelled"],
                    "balance_amount" => balance_amount,
                    "final_payment_status" => final_payment_status
                  }
                )
                logger.save
              rescue => e
                Rails.logger.error "[ERROR][CONTAINER] #{e.message}\n#{e.backtrace.join("\n")}"
              end
            end
          rescue => e
            Rails.logger.error "[ERROR][TRANSACTION] #{e.message}\n#{e.backtrace.join("\n")}"
          end
        end

        if copy_document_pendings.empty?
          Rails.logger.info "[NO ACTION] No pending copy documents for user_id=#{user.id}"
          next
        end

        Rails.logger.info "[ACTION] Sending notifications for #{copy_document_pendings.size} pending items"
        # day = DateTime.now.strftime("%A").downcase

        copy_document_pendings.each do |pending|
          begin
            payload = {
              "user_name" => user.name,
              "app_link" => ENV["buyer_app_store_url"],
              "copy_documents" => [pending]
            }

            # === Per-notification dispatch logger ===
            dispatch_logger = MongoNotificationLogger.new(
              notification_type: "CopyDocument",
              meta: {
                user_id: user.id,
                user_name: user.name,
                company_id: user_company&.id,
                company_name: user_company&.name,
                company_type: company_type,
                sales_contract_number: pending['sales_contract_number'],
                container_number: pending['container_number'],
                copy_document_id: pending['copy_document_id'],
                invoice_id: pending['invoice_id'],
                phase: "dispatch"
              }
            )

            dispatch_logger.set_computed(:pending, pending)
            has_user_company = user_company.present?
            dispatch_logger.log_branch(path: "user_company_presence", condition_expression: "user_company.present?", result: has_user_company, branch_taken: has_user_company ? "send_notifications" : "skip_notifications", reason: has_user_company ? "User has company" : "No company", context: { user_id: user.id })

            if (user_company)
              Rails.logger.info "[EMAIL] Sending email/in-app to user_id=#{user.id}"
              EmailHelper.construct_conditional_email("CopyDocumentsEmail", "Email", "buyer", user, company_type, count_threshold, payload)
              dispatch_logger.log_notification(channel: "Email", template: "CopyDocumentsEmail", sent: true, dynamic_vars: payload)

              EmailHelper.construct_conditional_inapp_email("CopyDocumentsEmail", "Email", "buyer", user, company_type, count_threshold, payload)
              dispatch_logger.log_notification(channel: "InAppEmail", template: "CopyDocumentsEmail", sent: true, dynamic_vars: payload)
            else
              dispatch_logger.log_notification(channel: "Email", template: "CopyDocumentsEmail", sent: false, reason: "user_company not present")
              dispatch_logger.log_notification(channel: "InAppEmail", template: "CopyDocumentsEmail", sent: false, reason: "user_company not present")
            end

            # if (user_company)
            #   Rails.logger.info "[SMS] Sending SMS to user_id=#{user.id}"
            #   # SmsHelper.construct_conditional_sms("CopyDocumentsSms", "SMS", "buyer", user, company_type, count_threshold, payload)
            # end
            dispatch_logger.log_notification(channel: "SMS", template: "CopyDocumentsSms", sent: false, reason: "Commented out in source")

            if (user_company)
              invoice = Invoice.find_by(id: pending["invoice_id"])
              sales_contract = SalesContract.find_by(contract_number: pending["sales_contract_number"])

              dispatch_logger.log_data_extraction(source: "Invoice.find_by", field: "id", value: invoice&.id, description: "#{invoice ? 'FOUND' : 'NOT FOUND'}")
              dispatch_logger.log_data_extraction(source: "SalesContract.find_by", field: "contract_number", value: sales_contract&.contract_number, description: "#{sales_contract ? 'FOUND' : 'NOT FOUND'}")

              # === Branch: invoice and sales_contract presence ===
              both_present = invoice.present? && sales_contract.present?
              dispatch_logger.log_branch(path: "invoice_and_sales_contract_presence", condition_expression: "invoice && sales_contract", result: both_present, branch_taken: both_present ? "send_whatsapp" : "skip_whatsapp", reason: both_present ? "Both records found" : "Missing invoice or sales_contract", context: { invoice_present: invoice.present?, sales_contract_present: sales_contract.present? })

              unless invoice && sales_contract
                dispatch_logger.log_notification(channel: "Whatsapp", template: "CopyDocumentsWhatsapp", sent: false, reason: "Missing invoice or sales_contract")

                if (user_company)
                  PushHelper.construct_conditional_push("CopyDocumentsPush", "Push", "buyer", user, company_type, count_threshold, payload)
                  dispatch_logger.log_notification(channel: "Push", template: "CopyDocumentsPush", sent: true, dynamic_vars: payload)
                end

                dispatch_logger.set_decision(pending_triggered: has_user_company, reminder_triggered: false, summary: "Partial dispatch: WhatsApp skipped due to missing invoice/sales_contract")
                dispatch_logger.save
                next
              end

              containers = invoice.invoice_containers
              preference = sales_contract.preference

              whatsapp_vars = [
                invoice.invoice_number,
                invoice.bill_of_loading_number,
                sales_contract.contract_number,
                preference.name,
                containers.sum(&:loaded_metal_weight),
                containers.size
              ].map { |text| { type: "text", text: text.to_s } }

              button_1 = "copydocument&copy_document_id=#{pending['copy_document_id']}&container_id=#{containers.first&.id}&transaction_id=#{sales_contract.transaction_id}"

              Rails.logger.info "[WHATSAPP] Sending WhatsApp message to user_id=#{user.id}"
              WhatsappHelper.construct_conditional_whatsapp("CopyDocumentsWhatsapp", "Whatsapp", "buyer", user, company_type, count_threshold, whatsapp_vars, button_1, nil)
              dispatch_logger.log_notification(channel: "Whatsapp", template: "CopyDocumentsWhatsapp", sent: true, dynamic_vars: { whatsapp_vars: whatsapp_vars, button_1: button_1 })
            end

            Rails.logger.info "[PUSH] Sending push notification to user_id=#{user.id}"
            PushHelper.construct_conditional_push("CopyDocumentsPush", "Push", "buyer", user, company_type, count_threshold, payload)
            dispatch_logger.log_notification(channel: "Push", template: "CopyDocumentsPush", sent: true, dynamic_vars: payload)

            dispatch_logger.set_decision(pending_triggered: has_user_company, reminder_triggered: false, summary: "Dispatched CopyDocument notifications for sales_contract=#{pending['sales_contract_number']}, container=#{pending['container_number']}")
            dispatch_logger.save
          rescue => e
            Rails.logger.error "[ERROR][NOTIFICATION] #{e.message}\n#{e.backtrace.join("\n")}"
          end
        end
      rescue => e
        Rails.logger.error "[ERROR][USER LOOP] Error processing user_id=#{user.id}: #{e.message}\n#{e.backtrace.join("\n")}"
      end
    end
  end
end
