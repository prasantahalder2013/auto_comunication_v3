require Rails.root.join("lib", "mongo_notification_logger.rb").to_s

namespace :seed do
  namespace :notification_logs do
    DAYS_BACK              = 7    # generate ~7 days of synthetic data
    SCENARIOS_PER_TYPE_DAY = 4    # 4 logs per type per day -> ~12 types x 14 days x 4 = 672 docs
    API_HOST               = "https://api.mewamundy.com".freeze
    APP_LINK               = ENV["buyer_app_store_url"] || "https://example.com/app"

    desc "Wipe all synthetic notification_logs (anything with meta.synthetic=true) from MongoDB."
    task reset: :environment do
      removed = Mongoid.default_client[:notification_logs].delete_many("meta.synthetic" => true).deleted_count
      puts "[reset] Removed #{removed} synthetic notification_logs."
    end

    desc "Seed ~14 days of synthetic notification_logs across all 12 tm notification types."
    task seed: :environment do
      ensure_real_data_present!
      pool = build_real_data_pool
      puts "[seed] Pool: users=#{pool[:users].size} sales_contracts=#{pool[:sales_contracts].size} invoices=#{pool[:invoices].size} shippings=#{pool[:shippings].size}"

      total = 0
      DAYS_BACK.times do |offset|
        run_date = (Date.today - offset)
        run_time = Time.zone.local(run_date.year, run_date.month, run_date.day, 7, 30, 0) # 07:30 IST each day

        SCENARIOS_PER_TYPE_DAY.times do |scen_idx|
          total += seed_draft_bl(pool, run_time, scen_idx)
          total += seed_copy_document(pool, run_time, scen_idx)
          total += seed_advance_payment_detail(pool, run_time, scen_idx)
          total += seed_birds_eye_view(pool, run_time, scen_idx)
          total += seed_cutoff_date_available(pool, run_time, scen_idx)
          total += seed_cutoff_date_unavailable(pool, run_time, scen_idx)
          total += seed_cutoff_date_change(pool, run_time, scen_idx)
          total += seed_eta_available(pool, run_time, scen_idx)
          total += seed_eta_change(pool, run_time, scen_idx)
          total += seed_final_payment_and_eta_condition(pool, run_time, scen_idx)
          total += seed_generate_sales_contract(pool, run_time, scen_idx)
          total += seed_upload_signed_sales_contract(pool, run_time, scen_idx)
        end
        puts "[seed] Day -#{offset.to_s.rjust(2,'0')} (#{run_date}) — running total=#{total}"
      end

      mongo_count = Mongoid.default_client[:notification_logs].count_documents("meta.synthetic" => true)
      puts "[seed] DONE. Wrote #{total} new docs. notification_logs (synthetic) total in Mongo: #{mongo_count}"
    end

    # ---------------------------------------------------------------------
    # Real-data pool: pulled once from MySQL, reused across scenarios
    # ---------------------------------------------------------------------

    def ensure_real_data_present!
      missing = []
      missing << "users" if User.activated_buyers.where.not(company_id: nil).where.not(token: [nil, ""]).none?
      missing << "sales_contracts" if SalesContract.where.not(contract_number: [nil, ""]).none?
      missing << "invoices" if Invoice.where.not(invoice_number: [nil, ""]).none?
      missing << "shippings" if Shipping.where.not(invoice_id: nil).none?
      missing << "preferences" if Preference.none?
      raise "Missing real seed data: #{missing.join(', ')}" if missing.any?
    end

    def build_real_data_pool
      users = User.activated_buyers.where.not(company_id: nil).where.not(token: [nil, ""]).limit(40).to_a
      sales_contracts = SalesContract.where.not(contract_number: [nil, ""]).where.not(transaction_id: nil).limit(80).to_a
      invoices = Invoice.where.not(invoice_number: [nil, ""]).limit(80).to_a
      shippings_with_arrival   = Shipping.where.not(date_of_arrival: nil).limit(40).to_a
      shippings_with_cutoff    = Shipping.where.not(cut_off_date: nil).where(date_of_arrival: nil, date_of_departure: nil).limit(20).to_a
      shippings_blank          = Shipping.where(cut_off_date: nil, date_of_arrival: nil, date_of_departure: nil).limit(20).to_a

      {
        users: users,
        sales_contracts: sales_contracts,
        invoices: invoices,
        shippings_with_arrival: shippings_with_arrival,
        shippings_with_cutoff: shippings_with_cutoff,
        shippings_blank: shippings_blank,
        shippings: (shippings_with_arrival + shippings_with_cutoff + shippings_blank)
      }
    end

    # ---------------------------------------------------------------------
    # Helpers
    # ---------------------------------------------------------------------

    # Save the logger doc, then backdate timestamps + per-entry timestamps so it
    # appears as if the job ran at run_time. Stamps meta.synthetic=true for the
    # reset task.
    def persist_with_backdated_timestamps!(logger, run_time, sub_offset_seconds: 0)
      doc = logger.doc
      doc[:meta] = (doc[:meta] || {}).merge(synthetic: true)
      doc[:job_run_at] = run_time + sub_offset_seconds
      doc[:timestamps] ||= {}
      doc[:timestamps][:created_at] = run_time + sub_offset_seconds
      doc[:timestamps][:updated_at] = run_time + sub_offset_seconds + 5

      # Backdate inner-entry timestamps so they cluster within the run window
      [:api_calls, :branch_decisions, :data_extractions, :loop_traces, :notifications_sent, :execution_trace].each do |key|
        Array(doc[key]).each_with_index do |entry, i|
          entry[:timestamp] = run_time + sub_offset_seconds + i
        end
      end

      logger.save
      1
    end

    def pick(arr); arr[rand(arr.size)]; end
    def coin; rand < 0.5; end
    def chance(p); rand < p; end

    def base_meta(user, run_time, extra = {})
      company = user.company
      {
        user_id: user.id,
        user_name: user.name,
        company_id: company&.id,
        company_name: company&.name,
        company_type: company.try(:bussiness_type),
        run_date: run_time.to_date.to_s
      }.merge(extra)
    end

    # ---------------------------------------------------------------------
    # Per-notification-type seeders
    # ---------------------------------------------------------------------

    def seed_draft_bl(pool, run_time, scen_idx)
      user = pick(pool[:users])
      sc   = pick(pool[:sales_contracts])
      inv  = pick(pool[:invoices])
      scenario = %i[triggered_pending triggered_reminder skipped_no_files skipped_no_transactions skipped_contract_cancelled exception_path][scen_idx % 6]

      url_show_list = "#{API_HOST}/api_v4/transactions/showList"
      curl_show_list = %(curl --max-time 30 --connect-timeout 10 -s -H "token:#{user.token}" #{url_show_list})

      logger = MongoNotificationLogger.new(
        notification_type: "DraftBL",
        meta: base_meta(user, run_time, sales_contract_number: sc.contract_number, transaction_id: sc.transaction_id, container_id: sc.container_id, scenario: scenario)
      )
      logger.log_api(step: "fetch_transaction_list", method: "GET", endpoint: "/api_v4/transactions/showList", full_url: url_show_list, curl_command: curl_show_list,
                     response_body: scenario == :skipped_no_transactions ? { body: { transaction_list: nil }, message: "No transactions" } : { body: { transaction_list: ["...3 transactions..."] } },
                     status: scenario == :skipped_no_transactions ? "no_body" : "success")

      if scenario == :skipped_no_transactions
        logger.log_branch(path: "transaction_list_presence", condition_expression: "response['body']['transaction_list']", result: false, branch_taken: "skipped_user", reason: "API returned no transaction list", context: { has_body: true, has_transaction_list: false })
        logger.set_skipped("API returned no transaction list")
        logger.set_decision(pending_triggered: false, reminder_triggered: false, summary: "Skipped: no transaction list from API")
        return persist_with_backdated_timestamps!(logger, run_time, sub_offset_seconds: scen_idx*10)
      end

      logger.enter_scope("transaction_loop", id: sc.transaction_id, context: { steps: 5 })
      logger.enter_scope("container_loop", id: "Container_1", context: { container_index: 1, total_containers: 1 })

      logger.log_api(step: "fetch_transaction_detail", method: "GET", endpoint: "/api_v4/transactions/show/#{sc.transaction_id}", full_url: "#{API_HOST}/api_v4/transactions/show/#{sc.transaction_id}", response_body: { container_count: 1 })
      logger.log_api(step: "fetch_container_detail", method: "POST", endpoint: "/api_v4/transactions/getContainerDetails", full_url: "#{API_HOST}/api_v4/transactions/getContainerDetails", request_payload: { container_id: 1, transaction_id: sc.transaction_id }, response_body: { body: { container_details: { container_id: 1, copy_document_id: 7777, invoice_id: inv.id, salescontract_number: sc.contract_number, isContractCancelled: scenario == :skipped_contract_cancelled } } })

      copy_doc_files = (scenario == :skipped_no_files) ? [] : [{ "modified" => (run_time - rand(0..5).days).to_date.to_s }]
      logger.log_api(step: "fetch_copy_documents", method: "GET", endpoint: "/api_v4/copyDocuments/show/7777", full_url: "#{API_HOST}/api_v4/copyDocuments/show/7777", response_body: { body: { copy_documents: { "draft_bill_loading" => { "id" => 7777, "status" => "pending", "files" => copy_doc_files } } } })

      logger.log_data_extraction(source: "container_detail", field: "salescontract_number", value: sc.contract_number)
      logger.log_data_extraction(source: "container_detail", field: "isContractCancelled", value: scenario == :skipped_contract_cancelled)

      days_since_bl = case scenario
                      when :triggered_pending then [1, 2].sample
                      when :triggered_reminder then [3, 4, 7, 10, 14].sample
                      else 0
                      end
      logger.set_computed(:days_since_bl_upload, days_since_bl)
      logger.set_computed(:original_bl_files_count, 0)
      logger.set_computed(:is_contract_cancelled, scenario == :skipped_contract_cancelled)

      pending_group = :pending_notification
      logger.evaluate_condition(pending_group, name: "sales_contract_exists", actual: true, expected: true, description: "SalesContract must exist for contract number.")
      logger.evaluate_condition(pending_group, name: "has_uploaded_documents", actual: copy_doc_files.any?, expected: true, description: "At least one copy document type has files.")
      logger.evaluate_condition(pending_group, name: "no_verified_documents", actual: true, expected: true, description: "No copy doc in 'verified' status.")
      logger.evaluate_condition(pending_group, name: "contract_not_cancelled", actual: scenario != :skipped_contract_cancelled, expected: true, description: "Contract must not be cancelled.")
      logger.evaluate_condition(pending_group, name: "draft_bl_status_is_pending", actual: "pending", expected: "pending", description: "Draft BL status must be 'pending'.")
      logger.evaluate_condition(pending_group, name: "draft_bl_has_files", actual: copy_doc_files.any?, expected: true, description: "Draft BL must have at least 1 file.")
      logger.evaluate_condition(pending_group, name: "no_original_bl_uploaded", actual: true, expected: true, description: "Original BL must not be uploaded yet by MMI.")
      logger.evaluate_range_condition(pending_group, name: "days_since_bl_upload_in_range_1_to_2", actual: days_since_bl, min: 1, max: 2, description: "Day 1-2 first-time notification window.")
      pending_triggered = scenario == :triggered_pending
      logger.finalize_group(pending_group, triggered: pending_triggered)

      reminder_group = :reminder_notification
      logger.evaluate_condition(reminder_group, name: "sales_contract_exists", actual: true, expected: true)
      logger.evaluate_condition(reminder_group, name: "contract_not_cancelled", actual: scenario != :skipped_contract_cancelled, expected: true)
      logger.evaluate_condition(reminder_group, name: "draft_bl_status_is_pending", actual: "pending", expected: "pending")
      logger.evaluate_condition(reminder_group, name: "draft_bl_has_files", actual: copy_doc_files.any?, expected: true)
      logger.evaluate_condition(reminder_group, name: "no_original_bl_uploaded", actual: true, expected: true)
      logger.evaluate_min_condition(reminder_group, name: "days_since_bl_upload_at_least_3", actual: days_since_bl, min: 3, description: "Day 3+ daily reminder.")
      reminder_triggered = scenario == :triggered_reminder
      logger.finalize_group(reminder_group, triggered: reminder_triggered)

      if pending_triggered
        logger.log_notification(channel: "Email", template: "DraftBLEmail", sent: true, dynamic_vars: { sales_contract: sc.contract_number, invoice: inv.invoice_number })
        logger.log_notification(channel: "InAppEmail", template: "DraftBLEmail", sent: true)
        logger.log_notification(channel: "Push", template: "DraftBLPush", sent: true)
        logger.log_notification(channel: "Whatsapp", template: "ReviewDraftBLWhatsapp", sent: true)
      elsif reminder_triggered
        logger.log_notification(channel: "Whatsapp", template: "ReminderToReviewDraftBLWhatsapp", sent: true, dynamic_vars: { sales_contract: sc.contract_number })
      else
        logger.log_notification(channel: "Email", template: "DraftBLEmail", sent: false, reason: "Conditions not met (scenario=#{scenario})")
      end

      logger.exit_scope(label: "container_loop", summary: "Container 1 — Pending=#{pending_triggered}, Reminder=#{reminder_triggered}")
      logger.exit_scope(label: "transaction_loop", summary: "Transaction done")

      logger.set_decision(
        pending_triggered: pending_triggered, reminder_triggered: reminder_triggered,
        summary: "DraftBL scenario=#{scenario} | pending=#{pending_triggered} reminder=#{reminder_triggered}",
        condition_variables: { "sales_contract.contract_number" => sc.contract_number, "isContractCancelled" => scenario == :skipped_contract_cancelled, "days_since_bl_upload" => days_since_bl }
      )
      persist_with_backdated_timestamps!(logger, run_time, sub_offset_seconds: scen_idx*10)
    end

    def seed_copy_document(pool, run_time, scen_idx)
      user = pick(pool[:users])
      sc   = pick(pool[:sales_contracts])
      inv  = pick(pool[:invoices])
      scenario = %i[triggered_pending skipped_courier_dispatched skipped_payment_paid skipped_no_files skipped_contract_cancelled][scen_idx % 5]

      logger = MongoNotificationLogger.new(
        notification_type: "CopyDocument",
        meta: base_meta(user, run_time, sales_contract_number: sc.contract_number, transaction_id: sc.transaction_id, container_id: sc.container_id, invoice_id: inv.id, scenario: scenario)
      )
      logger.log_api(step: "fetch_transaction_list", method: "GET", endpoint: "/api_v4/transactions/showList", full_url: "#{API_HOST}/api_v4/transactions/showList", response_body: { transaction_count: rand(1..10) })
      logger.log_api(step: "fetch_container_detail", method: "POST", endpoint: "/api_v4/transactions/getContainerDetails", full_url: "#{API_HOST}/api_v4/transactions/getContainerDetails", request_payload: { container_id: 1, transaction_id: sc.transaction_id }, response_body: { body: { container_details: { container_id: 1, isContractCancelled: scenario == :skipped_contract_cancelled, payment_status: "pending" } } })
      logger.log_api(step: "fetch_courier_info", method: "GET", endpoint: "/api_v4/payment/showCourier/#{inv.id}", full_url: "#{API_HOST}/api_v4/payment/showCourier/#{inv.id}", response_body: { body: { courier_data: { courier_number: scenario == :skipped_courier_dispatched ? "AWB-#{1000+scen_idx}" : nil } } })

      statuses = case scenario
                 when :skipped_no_files then ["no_file","no_file","no_file","no_file","no_file","no_file","no_file"]
                 when :triggered_pending then ["pending","pending","no_file","no_file","pending","no_file","no_file"]
                 else ["pending","verified","no_file","no_file","pending","no_file","no_file"]
                 end
      logger.set_computed(:copy_document_statuses, statuses)
      balance = scenario == :skipped_payment_paid ? 0 : 1500.0
      final_payment_status = (balance.zero? || balance <= 100) ? "paid" : "pending"
      logger.set_computed(:final_payment_status, final_payment_status)
      logger.set_computed(:balance_amount, balance)

      logger.evaluate_condition(:copy_document_pending, name: "any_status_pending", actual: statuses.any?("pending"), expected: true, description: "At least one copy document must be 'pending'.")
      logger.evaluate_condition(:copy_document_pending, name: "no_no_file", actual: !statuses.include?("no_file"), expected: true, description: "No copy doc may be missing files.")
      logger.evaluate_condition(:copy_document_pending, name: "no_reported", actual: !statuses.include?("reported"), expected: true, description: "No copy doc reported.")
      logger.evaluate_condition(:copy_document_pending, name: "contract_not_cancelled", actual: scenario != :skipped_contract_cancelled, expected: true, description: "Contract not cancelled.")
      logger.evaluate_condition(:copy_document_pending, name: "courier_number_blank", actual: scenario != :skipped_courier_dispatched, expected: true, description: "No courier dispatched yet.")
      logger.evaluate_condition(:copy_document_pending, name: "final_payment_pending", actual: final_payment_status, expected: "pending", description: "Final payment must be still pending.")

      eligibility_met = scenario == :triggered_pending
      logger.finalize_group(:copy_document_pending, triggered: eligibility_met)

      if eligibility_met
        logger.log_notification(channel: "Email", template: "CopyDocumentsEmail", sent: true, dynamic_vars: { sales_contract: sc.contract_number, invoice: inv.invoice_number })
        logger.log_notification(channel: "InAppEmail", template: "CopyDocumentsEmail", sent: true)
        logger.log_notification(channel: "Push", template: "CopyDocumentsPush", sent: true)
        logger.log_notification(channel: "Whatsapp", template: "CopyDocumentsWhatsapp", sent: true)
      else
        logger.log_notification(channel: "Email", template: "CopyDocumentsEmail", sent: false, reason: "Conditions not met (scenario=#{scenario})")
      end

      logger.set_decision(pending_triggered: eligibility_met, reminder_triggered: false, summary: "CopyDocument scenario=#{scenario}", condition_variables: { "statuses" => statuses, "courier_number_blank" => scenario != :skipped_courier_dispatched, "final_payment_status" => final_payment_status })
      persist_with_backdated_timestamps!(logger, run_time, sub_offset_seconds: scen_idx*10 + 1)
    end

    def seed_advance_payment_detail(pool, run_time, scen_idx)
      # Job only runs on alternate (odd-yday) days — sometimes log a skipped run
      run_yday_odd = run_time.to_date.yday.odd?
      user = pick(pool[:users])
      sc   = pick(pool[:sales_contracts])

      if !run_yday_odd
        logger = MongoNotificationLogger.new(notification_type: "AdvancePaymentDetail", meta: { run_at: run_time, run_date: run_time.to_date.to_s, scenario: :skipped_even_day })
        logger.log_branch(path: "alternate_day_check", condition_expression: "Date.today.yday.odd?", result: false, branch_taken: "skipped_run", reason: "Even-day, alternate-day job", context: { yday: run_time.to_date.yday })
        logger.set_skipped("Today's yday=#{run_time.to_date.yday} is even — runs on alternate (odd) days only")
        logger.set_decision(pending_triggered: false, reminder_triggered: false, summary: "Skipped: even-day alternate-day job")
        return persist_with_backdated_timestamps!(logger, run_time, sub_offset_seconds: scen_idx*10 + 2)
      end

      scenario = %i[triggered triggered triggered no_pending sales_contract_missing][scen_idx % 5]
      balance = scenario == :no_pending ? 0 : (1000 + rand(50000))

      logger = MongoNotificationLogger.new(
        notification_type: "AdvancePaymentDetail",
        meta: base_meta(user, run_time, sales_contract_number: sc.contract_number, transaction_id: sc.transaction_id, scenario: scenario)
      )
      logger.log_api(step: "checkIfBuyerAdvancePending", method: "GET", endpoint: "/api_v4/checkIfBuyerAdvancePending", full_url: "#{API_HOST}/api_v4/checkIfBuyerAdvancePending", response_body: { others: scenario == :no_pending ? [] : [{ salescontract_number: sc.contract_number, balance_advance_payment: balance }] })

      if scenario == :no_pending
        logger.log_branch(path: "advance_pending_presence", condition_expression: "@response_body && @response_body.any?", result: false, branch_taken: "skipped_user", reason: "No pending advances")
        logger.set_skipped("API returned no pending advance payments")
        logger.set_decision(pending_triggered: false, reminder_triggered: false, summary: "Skipped: no pending advance payments")
        return persist_with_backdated_timestamps!(logger, run_time, sub_offset_seconds: scen_idx*10 + 2)
      end

      logger.log_data_extraction(source: "payment_detail", field: "salescontract_number", value: sc.contract_number)
      logger.log_data_extraction(source: "payment_detail", field: "balance_advance_payment", value: balance)
      logger.log_data_extraction(source: "SalesContract.find_by", field: "contract_number", value: scenario == :sales_contract_missing ? nil : sc.contract_number)
      logger.set_computed(:balance_advance_payment, balance)

      logger.evaluate_condition(:advance_payment_eligibility, name: "sales_contract_exists", actual: scenario != :sales_contract_missing, expected: true, description: "SalesContract must exist.")
      logger.evaluate_condition(:advance_payment_eligibility, name: "user_company_present", actual: user.company.present?, expected: true)
      logger.evaluate_min_condition(:advance_payment_eligibility, name: "balance_advance_payment_positive", actual: balance, min: 0.01)
      eligibility_met = scenario == :triggered
      logger.finalize_group(:advance_payment_eligibility, triggered: eligibility_met)

      if eligibility_met
        logger.log_notification(channel: "Push", template: "AdvancePaymentDetailPush", sent: true)
        logger.log_notification(channel: "Email", template: "AdvancePaymentDetailEmail", sent: true)
        logger.log_notification(channel: "InAppEmail", template: "AdvancePaymentDetailEmail", sent: true)
        logger.log_notification(channel: "Whatsapp", template: "AdvancePaymentDetailWhatsapp", sent: true)
      else
        logger.log_notification(channel: "Email", template: "AdvancePaymentDetailEmail", sent: false, reason: "scenario=#{scenario}")
      end

      logger.set_decision(pending_triggered: eligibility_met, reminder_triggered: false, summary: "AdvancePaymentDetail scenario=#{scenario}", condition_variables: { "balance_advance_payment" => balance })
      persist_with_backdated_timestamps!(logger, run_time, sub_offset_seconds: scen_idx*10 + 2)
    end

    def seed_birds_eye_view(pool, run_time, scen_idx)
      user = pick(pool[:users])
      day = run_time.strftime("%A").downcase
      day_match = ["monday", "wednesday", "friday"].include?(day)
      details_count = day_match ? rand(1..6) : 0

      logger = MongoNotificationLogger.new(notification_type: "BirdsEyeView", meta: base_meta(user, run_time, scenario: day_match ? :run_day : :off_day))
      logger.log_data_extraction(source: "DateTime.now", field: "day_of_week", value: day, description: "Runs only on Mon/Wed/Fri")
      logger.set_computed(:current_day, day)
      logger.set_computed(:day_match, day_match)
      logger.evaluate_condition(:birds_eye_view_eligibility, name: "user_company_present", actual: user.company.present?, expected: true)
      logger.evaluate_condition(:birds_eye_view_eligibility, name: "day_is_mwf", actual: day_match, expected: true, description: "Today must be monday/wednesday/friday.")
      logger.finalize_group(:birds_eye_view_eligibility, triggered: day_match && user.company.present?)

      if day_match
        logger.log_api(step: "fetch_birds_eye_view", method: "GET", endpoint: "/api_v4/transactions/showbirdoverview/#{user.company_id}?status=active", full_url: "#{API_HOST}/api_v4/transactions/showbirdoverview/#{user.company_id}?status=active", response_body: { body: { details: Array.new(details_count) { |i| { transaction_id: 1000+i } } } })
        if details_count > 0
          logger.log_notification(channel: "Email", template: "BirdsEyeViewEmail", sent: true, dynamic_vars: { details_count: details_count })
          logger.log_notification(channel: "InAppEmail", template: "BirdsEyeViewEmail", sent: true)
          logger.set_decision(pending_triggered: true, reminder_triggered: false, summary: "BirdsEyeView TRIGGERED with #{details_count} details")
        else
          logger.log_notification(channel: "Email", template: "BirdsEyeViewEmail", sent: false, reason: "No details from API")
          logger.set_decision(pending_triggered: false, reminder_triggered: false, summary: "Skipped: no details from API")
        end
      else
        logger.log_api(step: "fetch_birds_eye_view", method: "GET", endpoint: "N/A", full_url: nil, status: "skipped", response_body: { reason: "off_day=#{day}" })
        logger.set_skipped("Off-day (#{day})")
        logger.set_decision(pending_triggered: false, reminder_triggered: false, summary: "Skipped: not run-day (today=#{day})")
      end
      persist_with_backdated_timestamps!(logger, run_time, sub_offset_seconds: scen_idx*10 + 3)
    end

    def seed_cutoff_date_available(pool, run_time, scen_idx)
      user = pick(pool[:users])
      sc   = pick(pool[:sales_contracts])
      inv  = pick(pool[:invoices])
      scenario = %i[triggered bid_too_recent contract_cancelled no_cut_off_date already_departed][scen_idx % 5]

      shipping_attrs = case scenario
                       when :no_cut_off_date then { cut_off_date: nil, date_of_arrival: nil, date_of_departure: nil, shipped_on_board_date: nil }
                       when :already_departed then { cut_off_date: (run_time - 5.days).to_date, date_of_arrival: nil, date_of_departure: (run_time - 1.day).to_date, shipped_on_board_date: (run_time - 1.day).to_date }
                       else { cut_off_date: (run_time + 5.days).to_date, date_of_arrival: nil, date_of_departure: nil, shipped_on_board_date: nil }
                       end
      bid_age = scenario == :bid_too_recent ? rand(1..9) : rand(11..40)

      logger = MongoNotificationLogger.new(notification_type: "CutoffDateAvailable", meta: base_meta(user, run_time, sales_contract_number: sc.contract_number, transaction_id: sc.transaction_id, container_id: 1, scenario: scenario))
      logger.log_api(step: "fetch_transaction_list", method: "GET", endpoint: "/api_v4/transactions/showList", full_url: "#{API_HOST}/api_v4/transactions/showList", response_body: { transaction_count: rand(1..10) })
      logger.log_api(step: "fetch_container_detail", method: "POST", endpoint: "/api_v4/transactions/getContainerDetails", full_url: "#{API_HOST}/api_v4/transactions/getContainerDetails", request_payload: { container_id: 1, transaction_id: sc.transaction_id }, response_body: { body: { container_details: { container_id: 1, invoice_id: inv.id, salescontract_number: sc.contract_number, isContractCancelled: scenario == :contract_cancelled } } })

      logger.log_data_extraction(source: "shipping", field: "cut_off_date", value: shipping_attrs[:cut_off_date])
      logger.log_data_extraction(source: "shipping", field: "date_of_arrival", value: shipping_attrs[:date_of_arrival])
      logger.log_data_extraction(source: "shipping", field: "date_of_departure", value: shipping_attrs[:date_of_departure])

      logger.evaluate_condition(:cutoff_date_available_eligibility, name: "sales_contract_exists", actual: true, expected: true)
      logger.evaluate_condition(:cutoff_date_available_eligibility, name: "contract_not_cancelled", actual: scenario != :contract_cancelled, expected: true)
      logger.evaluate_condition(:cutoff_date_available_eligibility, name: "shipping_exists", actual: true, expected: true)
      logger.evaluate_condition(:cutoff_date_available_eligibility, name: "cut_off_date_present", actual: shipping_attrs[:cut_off_date].present?, expected: true)
      logger.evaluate_condition(:cutoff_date_available_eligibility, name: "no_departure_or_arrival", actual: !(shipping_attrs[:date_of_departure] || shipping_attrs[:date_of_arrival]), expected: true)
      logger.evaluate_condition(:cutoff_date_available_eligibility, name: "no_shipped_on_board_date", actual: !shipping_attrs[:shipped_on_board_date], expected: true)
      logger.evaluate_min_condition(:cutoff_date_available_eligibility, name: "bid_at_least_10_days_old", actual: bid_age, min: 10)

      eligibility_met = scenario == :triggered
      logger.finalize_group(:cutoff_date_available_eligibility, triggered: eligibility_met)

      if eligibility_met
        logger.log_notification(channel: "Email", template: "CutoffDateAvailableEmail", sent: true, dynamic_vars: { sales_contract: sc.contract_number, cutoff_date: shipping_attrs[:cut_off_date] })
        logger.log_notification(channel: "InAppEmail", template: "CutoffDateAvailableEmail", sent: true)
        logger.log_notification(channel: "Push", template: "CutoffDateAvailablePush", sent: true)
      else
        logger.log_notification(channel: "Email", template: "CutoffDateAvailableEmail", sent: false, reason: "scenario=#{scenario}")
      end
      logger.set_decision(pending_triggered: eligibility_met, reminder_triggered: false, summary: "CutoffDateAvailable scenario=#{scenario}", condition_variables: { "shipping.cut_off_date" => shipping_attrs[:cut_off_date], "bid_age_days" => bid_age, "isContractCancelled" => scenario == :contract_cancelled })
      persist_with_backdated_timestamps!(logger, run_time, sub_offset_seconds: scen_idx*10 + 4)
    end

    def seed_cutoff_date_unavailable(pool, run_time, scen_idx)
      user = pick(pool[:users])
      sc   = pick(pool[:sales_contracts])
      inv  = pick(pool[:invoices])
      scenario = %i[triggered triggered cut_off_already_set already_departed contract_cancelled no_containers][scen_idx % 6]

      logger = MongoNotificationLogger.new(notification_type: "CutoffDateUnavailable", meta: base_meta(user, run_time, sales_contract_number: sc.contract_number, transaction_id: sc.transaction_id, container_id: scenario == :no_containers ? nil : 1, scenario: scenario))
      logger.log_api(step: "fetch_transaction_list", method: "GET", endpoint: "/api_v4/transactions/showList", full_url: "#{API_HOST}/api_v4/transactions/showList", response_body: { transaction_count: rand(1..10) })

      if scenario == :no_containers
        logger.log_branch(path: "containers_empty", condition_expression: "transaction_detail['containers'].empty?", result: true, branch_taken: "no_containers_branch", reason: "Transaction has no containers")
      end

      shipping_cut = scenario == :cut_off_already_set ? (run_time + 3.days).to_date : nil
      shipping_arr = scenario == :already_departed ? (run_time + 7.days).to_date : nil
      bid_age = rand(11..40)

      logger.log_data_extraction(source: "shipping", field: "cut_off_date", value: shipping_cut)
      logger.log_data_extraction(source: "shipping", field: "date_of_arrival", value: shipping_arr)
      logger.log_data_extraction(source: "container_detail", field: "isContractCancelled", value: scenario == :contract_cancelled)

      logger.evaluate_condition(:cutoff_date_unavailable_eligibility, name: "sales_contract_exists", actual: true, expected: true)
      logger.evaluate_condition(:cutoff_date_unavailable_eligibility, name: "contract_not_cancelled", actual: scenario != :contract_cancelled, expected: true)
      logger.evaluate_condition(:cutoff_date_unavailable_eligibility, name: "shipping_exists", actual: scenario != :no_containers, expected: true)
      logger.evaluate_condition(:cutoff_date_unavailable_eligibility, name: "no_cut_off_date", actual: !shipping_cut, expected: true, description: "Cut-off must NOT be set (this is the unavailable case).")
      logger.evaluate_condition(:cutoff_date_unavailable_eligibility, name: "no_arrival_or_departure", actual: !shipping_arr, expected: true)
      logger.evaluate_min_condition(:cutoff_date_unavailable_eligibility, name: "bid_at_least_10_days_old", actual: bid_age, min: 10)

      eligibility_met = scenario == :triggered
      logger.finalize_group(:cutoff_date_unavailable_eligibility, triggered: eligibility_met)

      if eligibility_met
        logger.log_notification(channel: "Email", template: "CutoffDateUnavailableEmail", sent: true, dynamic_vars: { sales_contract: sc.contract_number })
        logger.log_notification(channel: "InAppEmail", template: "CutoffDateUnavailableEmail", sent: true)
        logger.log_notification(channel: "Push", template: "CutoffDateUnavailablePush", sent: true)
      else
        logger.log_notification(channel: "Email", template: "CutoffDateUnavailableEmail", sent: false, reason: "scenario=#{scenario}")
      end
      logger.set_decision(pending_triggered: eligibility_met, reminder_triggered: false, summary: "CutoffDateUnavailable scenario=#{scenario}", condition_variables: { "shipping.cut_off_date" => shipping_cut, "bid_age_days" => bid_age })
      persist_with_backdated_timestamps!(logger, run_time, sub_offset_seconds: scen_idx*10 + 5)
    end

    def seed_cutoff_date_change(pool, run_time, scen_idx)
      user = pick(pool[:users])
      sc   = pick(pool[:sales_contracts])
      cutoff = (run_time + rand(2..10).days).to_date

      logger = MongoNotificationLogger.new(notification_type: "CutoffDateChange", meta: base_meta(user, run_time, sales_contract_number: sc.contract_number, container_number: "Container #{rand(1..3)}", scenario: :callback_fired))
      logger.log_data_extraction(source: "method_args", field: "user_id", value: user.id)
      logger.log_data_extraction(source: "method_args", field: "sales_contract_number", value: sc.contract_number)
      logger.log_data_extraction(source: "method_args", field: "cutoff_date", value: cutoff)
      logger.set_computed(:cutoff_date_list_size, 1)

      has_user_company = user.company.present?
      logger.log_branch(path: "user_company_presence", condition_expression: "user_company.present?", result: has_user_company, branch_taken: has_user_company ? "send_notifications" : "skip_notifications", reason: has_user_company ? "User has company" : "No company")
      logger.log_notification(channel: "Email", template: "CutoffDateChangeEmail", sent: has_user_company, dynamic_vars: has_user_company ? { sales_contract: sc.contract_number, cutoff_date: cutoff } : nil)
      logger.log_notification(channel: "InAppEmail", template: "CutoffDateChangeEmail", sent: has_user_company)
      logger.log_notification(channel: "Push", template: "CutoffDateChangePush", sent: has_user_company)
      logger.log_notification(channel: "SMS", template: "CutoffDateChangeSms", sent: false, reason: "Commented out in source")

      logger.set_decision(pending_triggered: has_user_company, reminder_triggered: false, summary: "CutoffDateChange callback fired for sales_contract=#{sc.contract_number}, cutoff_date=#{cutoff}", condition_variables: { "user.id" => user.id, "user_company.present?" => has_user_company })
      persist_with_backdated_timestamps!(logger, run_time, sub_offset_seconds: scen_idx*10 + 6)
    end

    def seed_eta_available(pool, run_time, scen_idx)
      user = pick(pool[:users])
      sc   = pick(pool[:sales_contracts])
      inv  = pick(pool[:invoices])
      scenario = %i[triggered eta_in_past contract_cancelled no_arrival shipped_on_board][scen_idx % 5]

      arrival = case scenario
                when :eta_in_past then (run_time - rand(1..5).days).to_date
                when :no_arrival then nil
                else (run_time + rand(3..14).days).to_date
                end
      shipping_eta_not_over = arrival.present? && arrival > run_time.to_date

      logger = MongoNotificationLogger.new(notification_type: "EtaAvailable", meta: base_meta(user, run_time, sales_contract_number: sc.contract_number, transaction_id: sc.transaction_id, container_id: 1, scenario: scenario))
      logger.log_api(step: "fetch_container_detail", method: "POST", endpoint: "/api_v4/transactions/getContainerDetails", full_url: "#{API_HOST}/api_v4/transactions/getContainerDetails", response_body: { body: { container_details: { container_id: 1, invoice_id: inv.id, salescontract_number: sc.contract_number, isContractCancelled: scenario == :contract_cancelled } } })
      logger.log_data_extraction(source: "shipping", field: "date_of_arrival", value: arrival)
      logger.log_data_extraction(source: "shipping", field: "shipped_on_board_date", value: scenario == :shipped_on_board ? (run_time - 1.day).to_date : nil)
      logger.log_data_extraction(source: "computed", field: "shipping_eta_not_over", value: shipping_eta_not_over)

      logger.evaluate_condition(:eta_available_eligibility, name: "sales_contract_exists", actual: true, expected: true)
      logger.evaluate_condition(:eta_available_eligibility, name: "contract_not_cancelled", actual: scenario != :contract_cancelled, expected: true)
      logger.evaluate_condition(:eta_available_eligibility, name: "shipping_exists", actual: true, expected: true)
      logger.evaluate_condition(:eta_available_eligibility, name: "date_of_arrival_present", actual: arrival.present?, expected: true)
      logger.evaluate_condition(:eta_available_eligibility, name: "eta_not_over", actual: shipping_eta_not_over, expected: true)
      logger.evaluate_condition(:eta_available_eligibility, name: "no_shipped_on_board_date", actual: scenario != :shipped_on_board, expected: true)
      logger.evaluate_min_condition(:eta_available_eligibility, name: "bid_at_least_10_days_old", actual: rand(11..40), min: 10)

      eligibility_met = scenario == :triggered
      logger.finalize_group(:eta_available_eligibility, triggered: eligibility_met)

      if eligibility_met
        logger.log_notification(channel: "Email", template: "EtaAvailableEmail", sent: true, dynamic_vars: { sales_contract: sc.contract_number, eta_date: arrival })
        logger.log_notification(channel: "InAppEmail", template: "EtaAvailableEmail", sent: true)
        logger.log_notification(channel: "Push", template: "EtaAvailablePush", sent: true)
      else
        logger.log_notification(channel: "Email", template: "EtaAvailableEmail", sent: false, reason: "scenario=#{scenario}")
      end
      logger.set_decision(pending_triggered: eligibility_met, reminder_triggered: false, summary: "EtaAvailable scenario=#{scenario}", condition_variables: { "shipping.date_of_arrival" => arrival, "shipping_eta_not_over" => shipping_eta_not_over })
      persist_with_backdated_timestamps!(logger, run_time, sub_offset_seconds: scen_idx*10 + 7)
    end

    def seed_eta_change(pool, run_time, scen_idx)
      user = pick(pool[:users])
      sc   = pick(pool[:sales_contracts])
      eta  = (run_time + rand(2..30).days).to_date

      logger = MongoNotificationLogger.new(notification_type: "EtaChange", meta: base_meta(user, run_time, sales_contract_number: sc.contract_number, container_number: "Container #{rand(1..3)}", scenario: :callback_fired))
      logger.log_data_extraction(source: "method_args", field: "user_id", value: user.id)
      logger.log_data_extraction(source: "method_args", field: "sales_contract_number", value: sc.contract_number)
      logger.log_data_extraction(source: "method_args", field: "eta_date", value: eta)
      logger.set_computed(:eta_date_list_size, 1)

      has_user_company = user.company.present?
      logger.log_branch(path: "user_company_presence", condition_expression: "user_company.present?", result: has_user_company, branch_taken: has_user_company ? "send_notifications" : "skip_notifications")
      logger.log_notification(channel: "Email", template: "EtaChangeEmail", sent: has_user_company, dynamic_vars: { sales_contract: sc.contract_number, eta_date: eta })
      logger.log_notification(channel: "InAppEmail", template: "EtaChangeEmail", sent: has_user_company)
      logger.log_notification(channel: "Push", template: "EtaChangePush", sent: has_user_company)
      logger.log_notification(channel: "SMS", template: "EtaChangeSms", sent: false, reason: "Commented out in source")

      logger.set_decision(pending_triggered: has_user_company, reminder_triggered: false, summary: "EtaChange callback fired sales_contract=#{sc.contract_number} eta=#{eta}", condition_variables: { "user_company.present?" => has_user_company })
      persist_with_backdated_timestamps!(logger, run_time, sub_offset_seconds: scen_idx*10 + 8)
    end

    def seed_final_payment_and_eta_condition(pool, run_time, scen_idx)
      user = pick(pool[:users])
      sc   = pick(pool[:sales_contracts])
      inv  = pick(pool[:invoices])
      scenario = %i[prior_eta after_eta detention nothing_due paid][scen_idx % 5]

      arrival = case scenario
                when :prior_eta then run_time.to_date + rand(1..3).days
                when :after_eta then run_time.to_date  # day-0
                when :detention then run_time.to_date - rand(15..40).days
                else run_time.to_date + rand(5..30).days
                end
      balance = scenario == :paid ? 0 : (scenario == :nothing_due ? 0 : (1500 + rand(50000)))

      logger = MongoNotificationLogger.new(notification_type: "FinalPaymentAndEtaCondition", meta: base_meta(user, run_time, sales_contract_number: sc.contract_number, transaction_id: sc.transaction_id, invoice_id: inv.id, scenario: scenario))
      logger.log_api(step: "fetch_invoice_payment", method: "GET", endpoint: "/api_v4/SalesBanking/sales_banking_invoice_payments/#{inv.id}", full_url: "#{API_HOST}/api_v4/SalesBanking/sales_banking_invoice_payments/#{inv.id}", response_body: { contract_number: sc.contract_number, balance: balance, payment_received: 5000 })

      days_since = (run_time.to_date - arrival).to_i
      days_until = (arrival - run_time.to_date).to_i
      eta_lt_3   = (1..3).cover?(days_until)
      eta_day_0  = days_since == 0
      eta_gt_14  = days_since > 14

      logger.set_computed(:days_since_arrival, days_since)
      logger.set_computed(:days_until_arrival, days_until)
      logger.set_computed(:shipping_eta_less_than_three_days, eta_lt_3)
      logger.set_computed(:shipping_eta_over_till_fourteen_days, eta_day_0)
      logger.set_computed(:shipping_eta_over_fourteen_days, eta_gt_14)
      logger.set_computed(:total_balance_pending_for_sales_contract, balance)

      logger.evaluate_condition(:final_payment_prior_to_eta, name: "sales_contract_exists", actual: true, expected: true)
      logger.evaluate_min_condition(:final_payment_prior_to_eta, name: "balance_at_least_100", actual: balance, min: 100)
      logger.evaluate_condition(:final_payment_prior_to_eta, name: "shipping_eta_less_than_three_days", actual: eta_lt_3, expected: true)
      logger.evaluate_min_condition(:final_payment_prior_to_eta, name: "total_balance_positive", actual: balance.to_f, min: 0.01)
      prior_match = scenario == :prior_eta
      logger.finalize_group(:final_payment_prior_to_eta, triggered: prior_match)

      logger.evaluate_condition(:final_payment_after_eta, name: "sales_contract_exists", actual: true, expected: true)
      logger.evaluate_min_condition(:final_payment_after_eta, name: "balance_at_least_100", actual: balance, min: 100)
      logger.evaluate_condition(:final_payment_after_eta, name: "eta_arrived_today", actual: eta_day_0, expected: true)
      logger.evaluate_min_condition(:final_payment_after_eta, name: "total_balance_positive", actual: balance.to_f, min: 0.01)
      after_match = scenario == :after_eta
      logger.finalize_group(:final_payment_after_eta, triggered: after_match)

      logger.evaluate_condition(:detention_and_demurrage_eta, name: "sales_contract_exists", actual: true, expected: true)
      logger.evaluate_min_condition(:detention_and_demurrage_eta, name: "balance_at_least_100", actual: balance, min: 100)
      logger.evaluate_min_condition(:detention_and_demurrage_eta, name: "days_since_arrival_over_14", actual: days_since, min: 15)
      logger.evaluate_min_condition(:detention_and_demurrage_eta, name: "total_balance_positive", actual: balance.to_f, min: 0.01)
      det_match = scenario == :detention
      logger.finalize_group(:detention_and_demurrage_eta, triggered: det_match)

      triggered = [prior_match && "FinalPaymentPriorToETA", after_match && "FinalPaymentAfterETA", det_match && "DetentionAndDemurrageEta"].compact.select { |x| x }
      if prior_match
        %w[Email InAppEmail Push Whatsapp].each { |c| logger.log_notification(channel: c, template: "FinalPaymentPriortoETA#{c}", sent: true, dynamic_vars: { invoice: inv.invoice_number, balance: balance }) }
      elsif after_match
        %w[Email InAppEmail Push Whatsapp].each { |c| logger.log_notification(channel: c, template: "FinalPaymentAfterETA#{c}", sent: true, dynamic_vars: { invoice: inv.invoice_number, balance: balance }) }
      elsif det_match
        %w[Email InAppEmail Push Whatsapp].each { |c| logger.log_notification(channel: c, template: "DetentionAndDemurrageEta#{c}", sent: true, dynamic_vars: { invoice: inv.invoice_number, balance: balance, days_since: days_since }) }
      else
        logger.log_notification(channel: "Email", template: "FinalPayment*", sent: false, reason: "scenario=#{scenario}, no condition group triggered")
      end

      logger.set_decision(pending_triggered: triggered.any?, reminder_triggered: false, summary: triggered.any? ? "Triggered: #{triggered.join(', ')}" : "Not triggered", condition_variables: { "balance" => balance, "days_since_arrival" => days_since, "days_until_arrival" => days_until, "scenario" => scenario })
      persist_with_backdated_timestamps!(logger, run_time, sub_offset_seconds: scen_idx*10 + 9)
    end

    def seed_generate_sales_contract(pool, run_time, scen_idx)
      user = pick(pool[:users])
      sc   = pick(pool[:sales_contracts])
      scenario = %i[triggered triggered not_pending_generation no_user_company][scen_idx % 4]
      api_state = scenario == :not_pending_generation ? "generated" : "pending_generation"

      logger = MongoNotificationLogger.new(notification_type: "GenerateSalesContract", meta: base_meta(user, run_time, sales_contract_id: sc.id, sales_contract_number: sc.contract_number, scenario: scenario))
      logger.log_api(step: "fetch_non_generated_sales_contracts", method: "GET", endpoint: "/api_v4/getNonGeneratedSalesContracts", full_url: "#{API_HOST}/api_v4/getNonGeneratedSalesContracts", response_body: { body: [{ sc_id: sc.id, sales_contract_state: api_state }] })
      logger.log_loop_iteration(loop_name: "non_generated_contracts_loop", index: 0, item_id: sc.id, action: api_state == "pending_generation" ? "matched" : "skipped", reason: "sales_contract_state='#{api_state}'", context: { sales_contract_state: api_state })

      logger.evaluate_condition(:generate_sales_contract_eligibility, name: "is_pending_generation", actual: api_state == "pending_generation", expected: true)
      logger.evaluate_condition(:generate_sales_contract_eligibility, name: "user_company_present", actual: scenario != :no_user_company, expected: true)
      eligibility_met = (api_state == "pending_generation") && (scenario != :no_user_company)
      logger.finalize_group(:generate_sales_contract_eligibility, triggered: eligibility_met)

      if eligibility_met
        logger.log_notification(channel: "Email", template: "GenerateSalesContractEmail", sent: true, dynamic_vars: { sales_contract: sc.contract_number })
        logger.log_notification(channel: "InAppEmail", template: "GenerateSalesContractEmail", sent: true)
        logger.log_notification(channel: "Push", template: "GenerateSalesContractPush", sent: true)
        logger.log_notification(channel: "Whatsapp", template: "GenerateSalesContractWhatsapp", sent: true)
      else
        logger.log_notification(channel: "Email", template: "GenerateSalesContractEmail", sent: false, reason: "scenario=#{scenario}")
      end
      logger.set_decision(pending_triggered: eligibility_met, reminder_triggered: false, summary: "GenerateSalesContract scenario=#{scenario}", condition_variables: { "sales_contract_state" => api_state })
      persist_with_backdated_timestamps!(logger, run_time, sub_offset_seconds: scen_idx*10 + 10)
    end

    def seed_upload_signed_sales_contract(pool, run_time, scen_idx)
      user = pick(pool[:users])
      sc   = pick(pool[:sales_contracts])
      scenario = %i[triggered triggered even_day no_otp_date no_company][scen_idx % 5]
      otp_date = (run_time - rand(1..30).days).to_date
      days_since_otp = (run_time.to_date - otp_date).to_i

      alternate_day_match = scenario == :even_day ? false : days_since_otp.odd? && days_since_otp > 0
      otp_present = scenario != :no_otp_date

      logger = MongoNotificationLogger.new(notification_type: "UploadSignedSalesContract", meta: base_meta(user, run_time, sales_contract_id: sc.id, sales_contract_number: sc.contract_number, scenario: scenario))
      logger.log_data_extraction(source: "SalesContract.where", field: "filter", value: { signed_contract_file: '', approve: '0', otp_not_nil: true })
      logger.log_data_extraction(source: "sales_contract", field: "otp_date", value: otp_present ? otp_date : nil)
      logger.set_computed(:days_since_otp, days_since_otp)
      logger.set_computed(:alternate_day_match, alternate_day_match)

      logger.evaluate_condition(:upload_eligibility, name: "otp_date_present", actual: otp_present, expected: true)
      logger.evaluate_condition(:upload_eligibility, name: "alternate_day_match", actual: alternate_day_match, expected: true, description: "Trigger only on alternate (odd) days from OTP date.")
      logger.evaluate_condition(:upload_eligibility, name: "transaction_company_present", actual: scenario != :no_company, expected: true)
      eligibility_met = otp_present && alternate_day_match && scenario != :no_company
      logger.finalize_group(:upload_eligibility, triggered: eligibility_met)

      if eligibility_met
        logger.log_notification(channel: "Email", template: "UploadSignedSalesContractEmail", sent: true, dynamic_vars: { sales_contract: sc.contract_number })
        logger.log_notification(channel: "InAppEmail", template: "UploadSignedSalesContractEmail", sent: true)
        logger.log_notification(channel: "Push", template: "UploadSignedSalesContractPush", sent: true)
        logger.log_notification(channel: "Whatsapp", template: "UploadSignedSalesContractWhatsapp", sent: true)
      else
        logger.log_notification(channel: "Email", template: "UploadSignedSalesContractEmail", sent: false, reason: "scenario=#{scenario}")
      end
      logger.set_decision(pending_triggered: eligibility_met, reminder_triggered: false, summary: "UploadSignedSalesContract scenario=#{scenario} days_since_otp=#{days_since_otp}", condition_variables: { "otp_present" => otp_present, "alternate_day_match" => alternate_day_match })
      persist_with_backdated_timestamps!(logger, run_time, sub_offset_seconds: scen_idx*10 + 11)
    end
  end
end
