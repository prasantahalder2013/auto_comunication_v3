class Tm::DraftBl
  def self.perform
    puts "performing DraftBl Email,SMS,Push job."

    # buyers = User.activated_buyers
    buyers = User.where(id: [58269]) # --- IGNORE ---
    # buyers = User.where(id: [58225]) # --- IGNORE ---

    buyers.each do |user|
      # === Branch: user token check ===
      unless user.token.present?
        next
      end

      user_company = user.company
      company_type = user_company.try(:bussiness_type)
      count_threshold = 100000000

      Rails.logger.info "token:#{user.token}"
      Rails.logger.info "#{Figaro.env.api_host}/api_v4/transactions/showList"

      show_list_url = "#{Figaro.env.api_host}/api_v4/transactions/showList"
      show_list_curl = "curl --max-time 30 --connect-timeout 10 -s -H \"token:#{user.token}\" #{show_list_url}"
      res = %x[#{show_list_curl}]
      response = JSON.parse(res)
      ongoing_transactions = []
      draftbl_pendings = []
      draftbl_reported = []

      Rails.logger.info response

      # === Branch: transaction list presence ===
      has_body = response["body"].present?
      has_transaction_list = has_body && response["body"]["transaction_list"].present?

      unless has_transaction_list
        Rails.logger.info "Skipping user #{user.id}: API returned no transaction list. Message: #{response['message']}"

        logger = MongoNotificationLogger.new(
          notification_type: "DraftBL",
          meta: {
            user_id: user.id,
            user_name: user.name,
            company_id: user_company&.id,
            company_name: user_company&.name,
            company_type: company_type
          }
        )
        logger.log_api(
          step: "fetch_transaction_list",
          method: "GET",
          endpoint: "/api_v4/transactions/showList",
          full_url: show_list_url,
          curl_command: show_list_curl,
          response_body: response,
          status: has_body ? "empty_list" : "no_body"
        )
        logger.log_branch(
          path: "transaction_list_presence",
          condition_expression: "response['body'] && response['body']['transaction_list']",
          result: false,
          branch_taken: "skipped_user",
          reason: "API returned no transaction list",
          context: {
            has_body: has_body,
            has_transaction_list: has_transaction_list,
            api_message: response['message'],
            api_status: response['status']
          }
        )
        logger.set_skipped("API returned no transaction list. Message: #{response['message']}")
        logger.set_decision(pending_triggered: false, reminder_triggered: false, summary: "Skipped: no transaction list from API")
        logger.save

        next
      end

      # === Loop: filter transactions by steps ===
      transactions_list = response["body"]["transaction_list"]
      transactions_list.each_with_index do |transaction, t_idx|
        steps_val = transaction['steps'].to_i
        is_ongoing = (steps_val > 0) && (steps_val < 8)
        if is_ongoing
          ongoing_transactions << transaction
        end
      end

      # If no ongoing transactions, log and skip
      if ongoing_transactions.empty?
        logger = MongoNotificationLogger.new(
          notification_type: "DraftBL",
          meta: {
            user_id: user.id,
            user_name: user.name,
            company_id: user_company&.id,
            company_name: user_company&.name,
            company_type: company_type
          }
        )
        logger.log_api(
          step: "fetch_transaction_list",
          method: "GET",
          endpoint: "/api_v4/transactions/showList",
          full_url: show_list_url,
          curl_command: show_list_curl,
          response_body: response
        )
        transactions_list.each_with_index do |transaction, t_idx|
          steps_val = transaction['steps'].to_i
          logger.log_loop_iteration(
            loop_name: "transaction_filter",
            index: t_idx,
            item_id: transaction['transaction_id'],
            action: "excluded",
            reason: "steps=#{steps_val} is not in range 1..7",
            context: { steps: steps_val, transaction_id: transaction['transaction_id'] }
          )
        end
        logger.set_skipped("No ongoing transactions found. Total transactions: #{transactions_list.size}, all filtered out (steps not in 1..7)")
        logger.set_decision(pending_triggered: false, reminder_triggered: false, summary: "Skipped: no ongoing transactions (steps 1-7) found out of #{transactions_list.size} total")
        logger.save
        next
      end

      ongoing_transactions.each do |ongoing_transaction|
        # getting transaction detail
        show_txn_url = "#{Figaro.env.api_host}/api_v4/transactions/show/#{ongoing_transaction['transaction_id']}"
        show_txn_curl = "curl --max-time 30 --connect-timeout 10 -s -H \"token:#{user.token}\" #{show_txn_url}"
        Rails.logger.info "Executing curl request: #{show_txn_curl}"
        res = %x[#{show_txn_curl}]
        response = JSON.parse(res)
        transaction_detail = response["body"]["transaction_details"]

        transaction_detail["containers"].each_with_index do |container, i|

          # getting container detail (need salescontract_number to pick the right logger)
          container_detail_url = "#{Figaro.env.api_host}/api_v4/transactions/getContainerDetails"
          container_detail_curl = "curl --max-time 30 --connect-timeout 10 -s -H \"token:#{user.token}\" -X POST -d '{\"container_id\": #{container['container_id']}, \"transaction_id\": #{transaction_detail['transaction_id']}}' #{container_detail_url}"
          Rails.logger.info "Executing curl request: #{container_detail_curl}"
          res = %x[#{container_detail_curl}]
          response = JSON.parse(res)
          container_detail = response["body"]["container_details"]

          sc_number = container_detail["salescontract_number"]

          # === One log per container (notifications fire per container) ===
          logger = MongoNotificationLogger.new(
            notification_type: "DraftBL",
            meta: {
              user_id: user.id,
              user_name: user.name,
              company_id: user_company&.id,
              company_name: user_company&.name,
              company_type: company_type,
              sales_contract_number: sc_number,
              transaction_id: ongoing_transaction['transaction_id'],
              container_id: container_detail["container_id"],
              container_index: i + 1,
              total_transactions: transactions_list.size,
              ongoing_transactions_count: ongoing_transactions.size,
              total_containers_in_transaction: transaction_detail["containers"].size
            }
          )

          # Log transaction list API
          logger.log_api(
            step: "fetch_transaction_list",
            method: "GET",
            endpoint: "/api_v4/transactions/showList",
            full_url: show_list_url,
            curl_command: show_list_curl,
            response_body: { transaction_count: transactions_list.size, ongoing_count: ongoing_transactions.size }
          )

          # Log transaction filter
          transactions_list.each_with_index do |txn, t_idx|
            steps_val = txn['steps'].to_i
            is_ongoing = (steps_val > 0) && (steps_val < 8)
            logger.log_loop_iteration(
              loop_name: "transaction_filter",
              index: t_idx,
              item_id: txn['transaction_id'],
              action: is_ongoing ? "included" : "excluded",
              reason: is_ongoing ? "steps=#{steps_val} is in range 1..7 (ongoing)" : "steps=#{steps_val} is outside range 1..7",
              context: { steps: steps_val, transaction_id: txn['transaction_id'] }
            )
          end

          # === Enter scopes: transaction → container ===
          logger.enter_scope("transaction_loop", id: ongoing_transaction['transaction_id'], context: {
            transaction_id: ongoing_transaction['transaction_id'],
            steps: ongoing_transaction['steps'],
            total_ongoing: ongoing_transactions.size
          })
          logger.enter_scope("container_loop", id: "Container_#{i + 1}", context: {
            container_index: i + 1,
            container_api_id: container['container_id'],
            total_containers: transaction_detail["containers"].size
          })

          # Log transaction detail API
          logger.log_api(
            step: "fetch_transaction_detail",
            method: "GET",
            endpoint: "/api_v4/transactions/show/#{ongoing_transaction['transaction_id']}",
            full_url: show_txn_url,
            curl_command: show_txn_curl,
            response_body: { container_count: transaction_detail["containers"].size }
          )

          logger.log_data_extraction(source: "transaction_detail", field: "transaction_id", value: ongoing_transaction['transaction_id'], description: "Current transaction being processed")
          logger.log_data_extraction(source: "transaction_detail", field: "steps", value: ongoing_transaction['steps'], description: "Transaction step value (1-7 = ongoing)")
          logger.log_data_extraction(source: "transaction_detail", field: "containers.size", value: transaction_detail["containers"].size, description: "Number of containers in this transaction")

          # Log container detail API
          logger.log_api(
            step: "fetch_container_detail",
            method: "POST",
            endpoint: "/api_v4/transactions/getContainerDetails",
            full_url: container_detail_url,
            curl_command: container_detail_curl,
            request_payload: { container_id: container['container_id'], transaction_id: transaction_detail['transaction_id'] },
            response_body: response
          )

          logger.log_data_extraction(source: "container_detail", field: "container_id", value: container_detail["container_id"])
          logger.log_data_extraction(source: "container_detail", field: "copy_document_id", value: container_detail['copy_document_id'])
          logger.log_data_extraction(source: "container_detail", field: "invoice_id", value: container_detail['invoice_id'])
          logger.log_data_extraction(source: "container_detail", field: "salescontract_number", value: container_detail["salescontract_number"])
          logger.log_data_extraction(source: "container_detail", field: "isContractCancelled", value: container_detail["isContractCancelled"])

          # === Branch: copy_document_id check ===
          copy_doc_id_present = container_detail['copy_document_id'] != ""
          logger.log_branch(
            path: "copy_document_id_check",
            condition_expression: "container_detail['copy_document_id'] != ''",
            result: copy_doc_id_present,
            branch_taken: copy_doc_id_present ? "fetch_copy_documents" : "skip_copy_documents",
            reason: copy_doc_id_present ? "copy_document_id is present, fetching copy documents" : "copy_document_id is empty string — no copy documents to fetch",
            context: { copy_document_id: container_detail['copy_document_id'] }
          )

          if copy_doc_id_present
            logger.enter_scope("copy_documents_fetch", id: container_detail['copy_document_id'])
            copy_doc_url = "#{Figaro.env.api_host}/api_v4/copyDocuments/show/#{container_detail['copy_document_id']}"
            copy_doc_curl = "curl --max-time 30 --connect-timeout 10 -s -H \"token:#{user.token}\" #{copy_doc_url}"
            Rails.logger.info "Executing curl request: #{copy_doc_curl}"
            res = %x[#{copy_doc_curl}]
            response = JSON.parse(res)
            copy_documents = response["body"]["copy_documents"]
            copy_document_for_draft_bill_loading = response["body"]["copy_documents"]["draft_bill_loading"]

            logger.log_api(
              step: "fetch_copy_documents",
              method: "GET",
              endpoint: "/api_v4/copyDocuments/show/#{container_detail['copy_document_id']}",
              full_url: copy_doc_url,
              curl_command: copy_doc_curl,
              response_body: response
            )

            %w[seas_sales_aggrement seas_invoices customer_letter shipping_line_letter draft_bill_loading psic insurance_copy].each do |doc_type|
              doc_obj = copy_documents[doc_type]
              logger.log_data_extraction(
                source: "copy_documents",
                field: doc_type,
                value: {
                  status: doc_obj ? doc_obj["status"] : nil,
                  files_count: doc_obj && doc_obj["files"] ? doc_obj["files"].size : 0,
                  has_files: doc_obj && doc_obj["files"] ? !doc_obj["files"].empty? : false
                },
                description: "Copy document type '#{doc_type}' — status and file count"
              )
            end

            logger.log_data_extraction(source: "copy_documents.draft_bill_loading", field: "id", value: copy_document_for_draft_bill_loading["id"], description: "Draft BL document ID")
            logger.log_data_extraction(source: "copy_documents.draft_bill_loading", field: "status", value: copy_document_for_draft_bill_loading["status"], description: "Draft BL approval status")
            logger.log_data_extraction(source: "copy_documents.draft_bill_loading", field: "files", value: copy_document_for_draft_bill_loading["files"], description: "Draft BL uploaded files array")
            logger.exit_scope(label: "copy_documents_fetch", summary: "Fetched copy documents for copy_document_id=#{container_detail['copy_document_id']}")
          else
            copy_documents = nil
            copy_document_for_draft_bill_loading = {}

            logger.log_api(step: "fetch_copy_documents", method: "GET", endpoint: "N/A", full_url: nil, curl_command: nil, status: "skipped", response_body: { reason: "copy_document_id is empty" })
          end

          # === Branch: invoice_id check for original documents ===
          original_bill_lading_files = []
          invoice_id_present = container_detail['invoice_id'].present?
          original_docs_present = false
          logger.log_branch(
            path: "invoice_id_check_for_original_docs",
            condition_expression: "container_detail['invoice_id'].present?",
            result: invoice_id_present,
            branch_taken: invoice_id_present ? "fetch_original_documents" : "skip_original_documents",
            reason: invoice_id_present ? "invoice_id is present, fetching download document list" : "invoice_id is blank — cannot fetch original documents",
            context: { invoice_id: container_detail['invoice_id'] }
          )

          if invoice_id_present
            logger.enter_scope("original_documents_fetch", id: container_detail['invoice_id'], context: { invoice_id: container_detail['invoice_id'] })
            download_doc_url = "#{Figaro.env.api_host}/api_v4/copyDocuments/downloadDocumentList/#{container_detail['invoice_id']}"
            download_doc_curl = "curl --max-time 30 --connect-timeout 10 -s -H \"token:#{user.token}\" #{download_doc_url}"
            Rails.logger.info "Executing curl request: #{download_doc_curl}"
            res = %x[#{download_doc_curl}]
            response = JSON.parse(res)

            logger.log_api(
              step: "fetch_original_documents",
              method: "GET",
              endpoint: "/api_v4/copyDocuments/downloadDocumentList/#{container_detail['invoice_id']}",
              full_url: download_doc_url,
              curl_command: download_doc_curl,
              response_body: response
            )

            original_docs_present = response["body"]["original_documents"].present?
            logger.log_branch(
              path: "original_documents_presence",
              condition_expression: "response['body']['original_documents'].present?",
              result: original_docs_present,
              branch_taken: original_docs_present ? "scan_original_documents" : "no_original_documents_in_response",
              reason: original_docs_present ? "API returned original_documents array, scanning for 'Original Bill Lading'" : "API response body has no 'original_documents' key or it is nil/empty",
              context: {
                invoice_id: container_detail['invoice_id'],
                response_body_keys: response["body"]&.keys,
                original_documents_value: original_docs_present ? "array of #{response['body']['original_documents'].size} items" : response["body"]["original_documents"].inspect
              }
            )

            if original_docs_present
              logger.enter_scope("original_documents_scan", id: "#{response['body']['original_documents'].size}_docs", context: {
                total_original_documents: response["body"]["original_documents"].size,
                invoice_id: container_detail['invoice_id']
              })
              logger.set_computed(:original_documents_present, true)
              logger.set_computed(:original_documents_total_count, response["body"]["original_documents"].size)

              response["body"]["original_documents"].each_with_index do |r, doc_idx|
                is_bl = r["category"] == "Original Bill Lading"
                original_bill_lading_files << r["files"] if is_bl

                logger.log_loop_iteration(
                  loop_name: "original_documents_category_scan",
                  index: doc_idx,
                  item_id: r["id"] || r["_id"],
                  action: is_bl ? "matched" : "skipped",
                  reason: is_bl ? "Category is 'Original Bill Lading' — files collected" : "Category '#{r['category']}' does not match 'Original Bill Lading'",
                  context: { category: r["category"], files_count: r["files"].is_a?(Array) ? r["files"].size : 0, document_name: r["name"] || r["document_name"] }
                )
              end

              logger.set_computed(:original_bl_matched_count, original_bill_lading_files.size)
              logger.exit_scope(label: "original_documents_scan", summary: "Scanned #{response['body']['original_documents'].size} docs, found #{original_bill_lading_files.size} 'Original Bill Lading'")
            else
              logger.set_computed(:original_documents_present, false)
              logger.set_computed(:original_documents_skipped_reason, "response['body']['original_documents'] is nil/empty — no original documents returned by API for invoice_id: #{container_detail['invoice_id']}")
              logger.set_computed(:original_bl_matched_count, 0)
            end
            logger.exit_scope(label: "original_documents_fetch", summary: "Original docs fetch complete. BL files found: #{original_bill_lading_files.size}")
          else
            logger.log_api(step: "fetch_original_documents", method: "GET", endpoint: "N/A", full_url: nil, curl_command: nil, status: "skipped", response_body: { reason: "invoice_id is blank" })
            logger.set_computed(:original_documents_present, false)
            logger.set_computed(:original_documents_skipped_reason, "invoice_id is blank — API call was not made")
            logger.set_computed(:original_bl_matched_count, 0)
          end

          # === Copy document status extraction ===
          has_copy_documents = copy_documents.present?
          logger.log_branch(
            path: "copy_documents_status_extraction",
            condition_expression: "copy_documents.present?",
            result: has_copy_documents,
            branch_taken: has_copy_documents ? "extract_document_statuses" : "empty_status_array",
            reason: has_copy_documents ? "Copy documents exist — extracting per-type status" : "No copy documents available — copy_document_status will be empty array",
            context: { copy_document_id: container_detail['copy_document_id'], copy_documents_nil: copy_documents.nil? }
          )

          if copy_documents
            seas_sales_aggrement = copy_documents["seas_sales_aggrement"]["files"].empty? ? "no_file" : copy_documents["seas_sales_aggrement"]["status"]
            seas_invoices = copy_documents["seas_invoices"]["files"].empty? ? "no_file" : copy_documents["seas_invoices"]["status"]
            customer_letter = copy_documents["customer_letter"]["files"].empty? ? "no_file" : copy_documents["customer_letter"]["status"]
            shipping_line_letter = copy_documents["shipping_line_letter"]["files"].empty? ? "no_file" : copy_documents["shipping_line_letter"]["status"]
            draft_bill_loading = copy_documents["draft_bill_loading"]["files"].empty? ? "no_file" : copy_documents["draft_bill_loading"]["status"]
            psic = copy_documents["psic"]["files"].empty? ? "no_file" : copy_documents["psic"]["status"]
            insurance_copy = copy_documents["insurance_copy"]["files"].empty? ? "no_file" : copy_documents["insurance_copy"]["status"]

            copy_document_status = [seas_sales_aggrement, seas_invoices, customer_letter, shipping_line_letter, draft_bill_loading, psic, insurance_copy]

            {
              seas_sales_aggrement: seas_sales_aggrement, seas_invoices: seas_invoices, customer_letter: customer_letter,
              shipping_line_letter: shipping_line_letter, draft_bill_loading: draft_bill_loading, psic: psic, insurance_copy: insurance_copy
            }.each do |doc_type, derived_status|
              raw_status = copy_documents[doc_type.to_s]["status"]
              files_empty = copy_documents[doc_type.to_s]["files"].empty?
              logger.log_data_extraction(
                source: "copy_document_status_derivation", field: doc_type.to_s, value: derived_status,
                fallback_used: files_empty, fallback_value: files_empty ? "no_file (files array is empty, ignoring raw status '#{raw_status}')" : nil,
                description: "Derived status: files.empty?=#{files_empty}, raw_status='#{raw_status}', derived='#{derived_status}'"
              )
            end
          else
            copy_document_status = []
          end

          # === SalesContract lookup ===
          sales_contract = SalesContract.find_by(contract_number: container_detail["salescontract_number"])
          logger.log_data_extraction(
            source: "SalesContract.find_by", field: "contract_number", value: sales_contract&.contract_number,
            description: "Looked up SalesContract by contract_number='#{container_detail['salescontract_number']}' — #{sales_contract ? 'FOUND (id=' + sales_contract.id.to_s + ')' : 'NOT FOUND'}"
          )

          # === Draft BL status extraction ===
          raw_dbl_status = copy_document_for_draft_bill_loading['status']
          copy_document_for_draft_bill_loading_status = raw_dbl_status ? raw_dbl_status : "not_available"
          logger.log_data_extraction(source: "copy_document_for_draft_bill_loading", field: "status", value: copy_document_for_draft_bill_loading_status, fallback_used: raw_dbl_status.nil?, fallback_value: raw_dbl_status.nil? ? "not_available (raw status is nil)" : nil, description: "Draft BL status — raw='#{raw_dbl_status}', used='#{copy_document_for_draft_bill_loading_status}'")

          raw_dbl_files = copy_document_for_draft_bill_loading["files"]
          copy_document_for_draft_bill_loading_files_size = raw_dbl_files ? raw_dbl_files.size : 0
          logger.log_data_extraction(source: "copy_document_for_draft_bill_loading", field: "files.size", value: copy_document_for_draft_bill_loading_files_size, fallback_used: raw_dbl_files.nil?, fallback_value: raw_dbl_files.nil? ? "0 (files array is nil)" : nil, description: "Draft BL files count — raw_files=#{raw_dbl_files.nil? ? 'nil' : raw_dbl_files.size.to_s}, used=#{copy_document_for_draft_bill_loading_files_size}")

          # === Days since BL upload calculation ===
          latest_bl_file = copy_document_for_draft_bill_loading["files"]&.last
          bl_upload_date_str = latest_bl_file ? (latest_bl_file["modified"] || latest_bl_file["created"]) : nil
          days_since_bl_upload = bl_upload_date_str ? (Date.today - Date.parse(bl_upload_date_str)).to_i : 0

          logger.log_data_extraction(source: "copy_document_for_draft_bill_loading.files.last", field: "latest_bl_file", value: latest_bl_file, description: "Last file in draft_bill_loading files array — #{latest_bl_file ? 'found' : 'nil (no files)'}")
          if latest_bl_file
            logger.log_data_extraction(source: "latest_bl_file", field: "modified", value: latest_bl_file["modified"], description: "File 'modified' date field")
            logger.log_data_extraction(source: "latest_bl_file", field: "created", value: latest_bl_file["created"], description: "File 'created' date field")
            logger.log_data_extraction(source: "date_calculation", field: "bl_upload_date_str", value: bl_upload_date_str, fallback_used: latest_bl_file["modified"].nil?, fallback_value: latest_bl_file["modified"].nil? ? "Used 'created' date because 'modified' is nil" : nil, description: "Date used for days calculation")
          end
          logger.log_data_extraction(source: "date_calculation", field: "days_since_bl_upload", value: days_since_bl_upload, fallback_used: bl_upload_date_str.nil?, fallback_value: bl_upload_date_str.nil? ? "0 (no upload date available, defaulted to 0)" : nil, description: "Calculated: (Date.today=#{Date.today}) - (bl_upload_date=#{bl_upload_date_str || 'nil'}) = #{days_since_bl_upload} days")

          container = "Container #{i+1}"
          original_docs_present_flag = invoice_id_present && original_docs_present rescue false

          # === Computed values ===
          logger.set_computed(:copy_document_status_array, copy_document_status)
          logger.set_computed(:copy_document_status_details, {
            seas_sales_aggrement: copy_documents ? seas_sales_aggrement : nil, seas_invoices: copy_documents ? seas_invoices : nil,
            customer_letter: copy_documents ? customer_letter : nil, shipping_line_letter: copy_documents ? shipping_line_letter : nil,
            draft_bill_loading: copy_documents ? draft_bill_loading : nil, psic: copy_documents ? psic : nil, insurance_copy: copy_documents ? insurance_copy : nil
          })
          logger.set_computed(:copy_document_status_all_no_file, copy_document_status.all?("no_file"))
          logger.set_computed(:copy_document_status_includes_verified, copy_document_status.include?("verified"))
          logger.set_computed(:draft_bl_status, copy_document_for_draft_bill_loading_status)
          logger.set_computed(:draft_bl_files_count, copy_document_for_draft_bill_loading_files_size)
          logger.set_computed(:draft_bl_raw_files, raw_dbl_files)
          logger.set_computed(:bl_upload_date, bl_upload_date_str)
          logger.set_computed(:days_since_bl_upload, days_since_bl_upload)
          logger.set_computed(:today_date, Date.today.to_s)
          logger.set_computed(:original_bl_files_count, original_bill_lading_files.size)
          logger.set_computed(:is_contract_cancelled, container_detail["isContractCancelled"])
          logger.set_computed(:sales_contract_found, sales_contract.present?)
          logger.set_computed(:sales_contract_id, sales_contract&.id)
          logger.set_computed(:sales_contract_number, sales_contract&.contract_number)
          logger.set_computed(:has_copy_documents, copy_documents.present?)
          logger.set_computed(:copy_document_id, container_detail['copy_document_id'])
          logger.set_computed(:invoice_id, container_detail['invoice_id'])
          logger.set_computed(:container_label, container)
          logger.set_computed(:user_company_present, user_company.present?)
          logger.set_computed(:company_type, company_type)

          Rails.logger.info "copy_document_for_draft_bill_loading::::#{copy_documents} ------ bl_upload_date_str: #{bl_upload_date_str}"
          Rails.logger.info "sales_contract =========================== #{sales_contract&.contract_number}"
          Rails.logger.info "copy_document_status =========================== #{copy_document_status}"
          Rails.logger.info "copy_document_for_draft_bill_loading[status] ======================== #{copy_document_for_draft_bill_loading_status}"
          Rails.logger.info "copy_document_for_draft_bill_loading['files'].size ======================= #{copy_document_for_draft_bill_loading_files_size}"
          Rails.logger.info "container_detail['isContractCancelled'] ========================== #{container_detail['isContractCancelled']}"
          Rails.logger.info "original_bill_lading_files.size ============================== #{original_bill_lading_files.size}"
          Rails.logger.info "days_since_bl_upload ============================== #{days_since_bl_upload}"

          # === Evaluate PENDING conditions (Day 1-2) ===
          logger.enter_scope("pending_condition_evaluation", id: "Day_#{days_since_bl_upload}", context: { days_since_bl_upload: days_since_bl_upload, notification_window: "Day 1-2" })
          pending_group = :pending_notification

          logger.evaluate_condition(pending_group, name: "sales_contract_exists", actual: sales_contract.present?, expected: true, description: "SalesContract must exist for contract number '#{container_detail['salescontract_number']}'.", extra: { variables: { "sales_contract.present?" => sales_contract.present?, "sales_contract.id" => sales_contract&.id, "sales_contract.contract_number" => sales_contract&.contract_number, "container_detail['salescontract_number']" => container_detail["salescontract_number"] } })
          logger.evaluate_condition(pending_group, name: "has_uploaded_documents", actual: !copy_document_status.all?("no_file"), expected: true, description: "At least one copy document type must have files uploaded.", extra: { variables: { "copy_document_status" => copy_document_status, "copy_document_status.all?('no_file')" => copy_document_status.all?("no_file"), "!copy_document_status.all?('no_file')" => !copy_document_status.all?("no_file"), "copy_document_status_details" => { "seas_sales_aggrement" => copy_documents ? seas_sales_aggrement : nil, "seas_invoices" => copy_documents ? seas_invoices : nil, "customer_letter" => copy_documents ? customer_letter : nil, "shipping_line_letter" => copy_documents ? shipping_line_letter : nil, "draft_bill_loading" => copy_documents ? draft_bill_loading : nil, "psic" => copy_documents ? psic : nil, "insurance_copy" => copy_documents ? insurance_copy : nil } } })
          logger.evaluate_condition(pending_group, name: "no_verified_documents", actual: !copy_document_status.include?("verified"), expected: true, description: "No copy document should be in 'verified' status.", extra: { variables: { "copy_document_status" => copy_document_status, "copy_document_status.include?('verified')" => copy_document_status.include?("verified"), "!copy_document_status.include?('verified')" => !copy_document_status.include?("verified"), "verified_documents" => copy_document_status.select { |s| s == "verified" }.size } })
          logger.evaluate_condition(pending_group, name: "contract_not_cancelled", actual: !container_detail["isContractCancelled"], expected: true, description: "Contract must not be cancelled.", extra: { variables: { "container_detail['isContractCancelled']" => container_detail["isContractCancelled"], "!container_detail['isContractCancelled']" => !container_detail["isContractCancelled"], "isContractCancelled_type" => container_detail["isContractCancelled"].class.name } })
          logger.evaluate_condition(pending_group, name: "draft_bl_status_is_pending", actual: copy_document_for_draft_bill_loading_status, expected: "pending", description: "Draft BL status must be 'pending'.", extra: { variables: { "copy_document_for_draft_bill_loading_status" => copy_document_for_draft_bill_loading_status, "raw_dbl_status (from API)" => raw_dbl_status, "fallback_applied" => raw_dbl_status.nil?, "copy_document_for_draft_bill_loading['status']" => copy_document_for_draft_bill_loading['status'] } })
          logger.evaluate_condition(pending_group, name: "draft_bl_has_files", actual: copy_document_for_draft_bill_loading_files_size > 0, expected: true, description: "Draft BL must have at least 1 file uploaded.", extra: { variables: { "copy_document_for_draft_bill_loading_files_size" => copy_document_for_draft_bill_loading_files_size, "copy_document_for_draft_bill_loading_files_size > 0" => copy_document_for_draft_bill_loading_files_size > 0, "raw_dbl_files.nil?" => raw_dbl_files.nil?, "raw_dbl_files_count" => raw_dbl_files.nil? ? nil : raw_dbl_files.size, "copy_document_for_draft_bill_loading['files']" => raw_dbl_files } })
          logger.evaluate_condition(pending_group, name: "no_original_bl_uploaded", actual: original_bill_lading_files.size == 0, expected: true, description: "Original BL must not be uploaded yet by MMI.", extra: { variables: { "original_bill_lading_files.size" => original_bill_lading_files.size, "original_bill_lading_files.size == 0" => original_bill_lading_files.size == 0, "original_documents_present" => original_docs_present_flag, "invoice_id" => container_detail['invoice_id'] } })
          logger.evaluate_range_condition(pending_group, name: "days_since_bl_upload_in_range_1_to_2", actual: days_since_bl_upload, min: 1, max: 2, description: "Day 1-2 window for first-time notification.")
          logger.doc[:condition_evaluations][pending_group][:conditions].last[:variables] = { "days_since_bl_upload" => days_since_bl_upload, "bl_upload_date_str" => bl_upload_date_str, "Date.today" => Date.today.to_s, "latest_bl_file" => latest_bl_file, "days_since_bl_upload >= 1" => days_since_bl_upload >= 1, "days_since_bl_upload <= 2" => days_since_bl_upload <= 2 }

          pending_all_met = (sales_contract && !copy_document_status.all?("no_file") && !copy_document_status.include?("verified") && !container_detail["isContractCancelled"] && ((copy_document_for_draft_bill_loading_status == "pending") && (copy_document_for_draft_bill_loading_files_size > 0)) && (original_bill_lading_files.size == 0) && (days_since_bl_upload >= 1 && days_since_bl_upload <= 2))

          if pending_all_met
            logger.finalize_group(pending_group, triggered: true)

            invoice_present = container_detail["invoice_id"].present?
            logger.log_branch(path: "pending_invoice_lookup", condition_expression: "container_detail['invoice_id'].present?", result: invoice_present, branch_taken: invoice_present ? "lookup_invoice" : "use_na_invoice_number", reason: invoice_present ? "invoice_id present — looking up Invoice record" : "invoice_id is blank — using 'N/A'", context: { invoice_id: container_detail["invoice_id"] })

            if invoice_present
              invoice = Invoice.find(container_detail["invoice_id"])
              invoice_number = invoice.invoice_number
              logger.log_data_extraction(source: "Invoice.find", field: "invoice_number", value: invoice_number, description: "Invoice found for id=#{container_detail['invoice_id']}")
            else
              invoice_number = "N/A"
              logger.log_data_extraction(source: "fallback", field: "invoice_number", value: "N/A", fallback_used: true, fallback_value: "N/A", description: "No invoice_id — defaulting to 'N/A'")
            end

            u_bid = sales_contract.user_bid
            preference = sales_contract.preference
            logger.log_data_extraction(source: "sales_contract.user_bid", field: "bid_quantity", value: u_bid.bid_quantity, description: "Quantity from user bid")
            logger.log_data_extraction(source: "sales_contract.preference", field: "name", value: preference.name, description: "Product name from preference")
            logger.log_data_extraction(source: "sales_contract", field: "modified", value: sales_contract.modified, description: "Sales contract last modified date (used as purchase_date)")

            dynamic_vars = { 'qty' => u_bid.bid_quantity.to_s, 'product' => preference.name, 'purchase_date' => sales_contract.modified.strftime("%d %B, %Y"), 'sales_contract_number' => sales_contract.contract_number, 'container_number' => container, 'invoice_number' => invoice_number, 'number_of_containers' => transaction_detail["containers"].size.to_s, 'copy_document_id' => copy_document_for_draft_bill_loading["id"], 'salescontract_id' => sales_contract.id, 'container_id' => container_detail["container_id"], 'transaction_id' => transaction_detail["transaction_id"] }

            draftbl_pendings << dynamic_vars
          else
            logger.finalize_group(pending_group, triggered: false)
          end
          logger.exit_scope(label: "pending_condition_evaluation", summary: pending_all_met ? "TRIGGERED — all 8 conditions met" : "NOT triggered")

          # === Evaluate REMINDER conditions (Day 3+) ===
          logger.enter_scope("reminder_condition_evaluation", id: "Day_#{days_since_bl_upload}", context: { days_since_bl_upload: days_since_bl_upload, notification_window: "Day 3+" })
          reminder_group = :reminder_notification

          logger.evaluate_condition(reminder_group, name: "sales_contract_exists", actual: sales_contract.present?, expected: true, description: "SalesContract must exist.", extra: { variables: { "sales_contract.present?" => sales_contract.present?, "sales_contract.id" => sales_contract&.id, "sales_contract.contract_number" => sales_contract&.contract_number, "container_detail['salescontract_number']" => container_detail["salescontract_number"] } })
          logger.evaluate_condition(reminder_group, name: "contract_not_cancelled", actual: !container_detail["isContractCancelled"], expected: true, description: "Contract must not be cancelled.", extra: { variables: { "container_detail['isContractCancelled']" => container_detail["isContractCancelled"], "!container_detail['isContractCancelled']" => !container_detail["isContractCancelled"], "isContractCancelled_type" => container_detail["isContractCancelled"].class.name } })
          logger.evaluate_condition(reminder_group, name: "draft_bl_status_is_pending", actual: copy_document_for_draft_bill_loading_status, expected: "pending", description: "Draft BL status must be 'pending'.", extra: { variables: { "copy_document_for_draft_bill_loading_status" => copy_document_for_draft_bill_loading_status, "raw_dbl_status (from API)" => raw_dbl_status, "fallback_applied" => raw_dbl_status.nil? } })
          logger.evaluate_condition(reminder_group, name: "draft_bl_has_files", actual: copy_document_for_draft_bill_loading_files_size > 0, expected: true, description: "Draft BL must have at least 1 file.", extra: { variables: { "copy_document_for_draft_bill_loading_files_size" => copy_document_for_draft_bill_loading_files_size, "copy_document_for_draft_bill_loading_files_size > 0" => copy_document_for_draft_bill_loading_files_size > 0, "raw_dbl_files.nil?" => raw_dbl_files.nil?, "copy_document_for_draft_bill_loading['files']" => raw_dbl_files } })
          logger.evaluate_condition(reminder_group, name: "no_original_bl_uploaded", actual: original_bill_lading_files.size == 0, expected: true, description: "Original BL must not be uploaded yet.", extra: { variables: { "original_bill_lading_files.size" => original_bill_lading_files.size, "original_bill_lading_files.size == 0" => original_bill_lading_files.size == 0, "original_documents_present" => original_docs_present_flag, "invoice_id" => container_detail['invoice_id'] } })
          logger.evaluate_min_condition(reminder_group, name: "days_since_bl_upload_at_least_3", actual: days_since_bl_upload, min: 3, description: "Day 3+ — send daily WhatsApp reminder.")
          logger.doc[:condition_evaluations][reminder_group][:conditions].last[:variables] = { "days_since_bl_upload" => days_since_bl_upload, "bl_upload_date_str" => bl_upload_date_str, "Date.today" => Date.today.to_s, "latest_bl_file" => latest_bl_file, "days_since_bl_upload >= 3" => days_since_bl_upload >= 3 }

          reminder_all_met = (sales_contract && !container_detail["isContractCancelled"] && ((copy_document_for_draft_bill_loading_status == "pending") && (copy_document_for_draft_bill_loading_files_size > 0)) && (original_bill_lading_files.size == 0) && (days_since_bl_upload >= 3))

          if reminder_all_met
            logger.finalize_group(reminder_group, triggered: true)

            invoice_present_r = container_detail["invoice_id"].present?
            logger.log_branch(path: "reminder_invoice_lookup", condition_expression: "container_detail['invoice_id'].present?", result: invoice_present_r, branch_taken: invoice_present_r ? "lookup_invoice" : "use_na_invoice_number", reason: invoice_present_r ? "invoice_id present" : "invoice_id is blank — using 'N/A'", context: { invoice_id: container_detail["invoice_id"] })

            if invoice_present_r
              invoice = Invoice.find(container_detail["invoice_id"])
              invoice_number = invoice.invoice_number
              logger.log_data_extraction(source: "Invoice.find", field: "invoice_number", value: invoice_number, description: "Invoice found for id=#{container_detail['invoice_id']}")
            else
              invoice_number = "N/A"
              logger.log_data_extraction(source: "fallback", field: "invoice_number", value: "N/A", fallback_used: true, fallback_value: "N/A", description: "No invoice_id — defaulting to 'N/A'")
            end

            u_bid = sales_contract.user_bid
            preference = sales_contract.preference
            dynamic_vars = { 'qty' => u_bid.bid_quantity.to_s, 'product' => preference.name, 'purchase_date' => sales_contract.modified.strftime("%d %B, %Y"), 'sales_contract_number' => sales_contract.contract_number, 'container_number' => container, 'invoice_number' => invoice_number, 'number_of_containers' => transaction_detail["containers"].size.to_s, 'copy_document_id' => copy_document_for_draft_bill_loading["id"], 'salescontract_id' => sales_contract.id, 'container_id' => container_detail["container_id"], 'transaction_id' => transaction_detail["transaction_id"] }

            draftbl_reported << dynamic_vars
          else
            logger.finalize_group(reminder_group, triggered: false)
          end
          logger.exit_scope(label: "reminder_condition_evaluation", summary: reminder_all_met ? "TRIGGERED — all 6 conditions met" : "NOT triggered")

          # === Build decision summary ===
          pending_triggered = logger.doc[:condition_evaluations][:pending_notification]&.dig(:triggered) || false
          reminder_triggered = logger.doc[:condition_evaluations][:reminder_notification]&.dig(:triggered) || false
          pending_failed = logger.doc[:condition_evaluations][:pending_notification]&.dig(:failed_conditions) || []
          reminder_failed = logger.doc[:condition_evaluations][:reminder_notification]&.dig(:failed_conditions) || []

          summary_parts = []
          summary_parts << (pending_triggered ? "Pending notification TRIGGERED (Day #{days_since_bl_upload}). All 8 conditions met." : "Pending notification NOT triggered. Failed: [#{pending_failed.join(', ')}].")
          summary_parts << (reminder_triggered ? "Reminder notification TRIGGERED (Day #{days_since_bl_upload}). All 6 conditions met." : "Reminder notification NOT triggered. Failed: [#{reminder_failed.join(', ')}].")

          all_condition_variables = {
            "user.id" => user.id, "user.name" => user.name, "user_company.present?" => user_company.present?, "company_type" => company_type,
            "transaction_id" => ongoing_transaction['transaction_id'], "transaction_steps" => ongoing_transaction['steps'],
            "container_detail.container_id" => container_detail["container_id"], "container_detail.copy_document_id" => container_detail['copy_document_id'],
            "container_detail.invoice_id" => container_detail['invoice_id'], "container_detail.salescontract_number" => container_detail["salescontract_number"],
            "container_detail.isContractCancelled" => container_detail["isContractCancelled"],
            "sales_contract.present?" => sales_contract.present?, "sales_contract.id" => sales_contract&.id, "sales_contract.contract_number" => sales_contract&.contract_number,
            "copy_documents.present?" => copy_documents.present?, "copy_document_status" => copy_document_status,
            "copy_document_status.all?('no_file')" => copy_document_status.all?("no_file"), "copy_document_status.include?('verified')" => copy_document_status.include?("verified"),
            "copy_document_for_draft_bill_loading_status" => copy_document_for_draft_bill_loading_status, "raw_dbl_status" => raw_dbl_status,
            "copy_document_for_draft_bill_loading_files_size" => copy_document_for_draft_bill_loading_files_size, "raw_dbl_files" => raw_dbl_files,
            "original_bill_lading_files.size" => original_bill_lading_files.size, "original_documents_present_in_api" => original_docs_present_flag,
            "bl_upload_date_str" => bl_upload_date_str, "Date.today" => Date.today.to_s, "days_since_bl_upload" => days_since_bl_upload,
            "pending_all_conditions_met" => pending_all_met ? true : false, "reminder_all_conditions_met" => reminder_all_met ? true : false
          }

          logger.set_decision(
            pending_triggered: pending_triggered,
            reminder_triggered: reminder_triggered,
            summary: summary_parts.join(" | "),
            condition_variables: all_condition_variables
          )

          # === Exit scopes: container → transaction ===
          logger.exit_scope(label: "container_loop", summary: "Container #{i + 1} complete. Pending=#{pending_triggered}, Reminder=#{reminder_triggered}")
          logger.exit_scope(label: "transaction_loop", summary: "Transaction #{ongoing_transaction['transaction_id']} container #{i + 1}/#{transaction_detail['containers'].size} done")

          # === Save — one log document per container ===
          logger.save
        end
      end

      Rails.logger.info "===============================================draftbl_pendings=================================================="
      Rails.logger.info draftbl_pendings
      Rails.logger.info "================================================================================================================="

      if draftbl_pendings.size > 0
        draftbl_pendings.each do |draftbl_pending|
          if (user_company)
            EmailHelper.construct_conditional_email("DraftBLEmail", "Email", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "draftbls" => [draftbl_pending]})
            EmailHelper.construct_conditional_inapp_email("DraftBLEmail", "Email", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "draftbls" => [draftbl_pending]})
          end

          if (user_company)
            PushHelper.construct_conditional_push("DraftBLPush", "Push", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "draftbls" => [draftbl_pending]})
          end

          if (user_company)
            whatsapp_dynamic_vars = [
              { "type": "text", "text": draftbl_pending["invoice_number"] },
              { "type": "text", "text": draftbl_pending["sales_contract_number"] },
              { "type": "text", "text": draftbl_pending["product"] },
              { "type": "text", "text": draftbl_pending["qty"] },
              { "type": "text", "text": draftbl_pending["number_of_containers"] }
            ]

            button_1 = "draftbl&copy_document_id=#{draftbl_pending['copy_document_id']}&salescontract_id=#{draftbl_pending['salescontract_id']}&container_id=#{draftbl_pending['container_id']}&transaction_id=#{draftbl_pending['transaction_id']}"
            button_2 = nil
            WhatsappHelper.construct_conditional_whatsapp("ReviewDraftBLWhatsapp", "Whatsapp", "buyer", user, company_type, count_threshold, whatsapp_dynamic_vars, button_1, button_2)
          end
        end
      end

      Rails.logger.info "===============================================draftbl_reported=================================================="
      Rails.logger.info draftbl_reported
      Rails.logger.info "================================================================================================================="

      if draftbl_reported.size > 0
        draftbl_reported.each do |draftbl_pending|
          if (user_company)
            whatsapp_dynamic_vars = [
              { "type": "text", "text": draftbl_pending["invoice_number"] },
              { "type": "text", "text": draftbl_pending["sales_contract_number"] },
              { "type": "text", "text": draftbl_pending["product"] },
              { "type": "text", "text": draftbl_pending["qty"] },
              { "type": "text", "text": draftbl_pending["number_of_containers"] }
            ]

            button_1 = "draftbl&copy_document_id=#{draftbl_pending['copy_document_id']}&salescontract_id=#{draftbl_pending['salescontract_id']}&container_id=#{draftbl_pending['container_id']}&transaction_id=#{draftbl_pending['transaction_id']}"
            button_2 = nil
            WhatsappHelper.construct_conditional_whatsapp("ReminderToReviewDraftBLWhatsapp", "Whatsapp", "buyer", user, company_type, count_threshold, whatsapp_dynamic_vars, button_1, button_2)
          end
        end
      end
    end
  end
end
