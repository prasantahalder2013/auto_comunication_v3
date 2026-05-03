class Tm::UploadSignedSalesContract
  def self.perform
    puts "performing UploadSignedSalesContract Email,SMS,Push job."

    sales_contracts = SalesContract.where(signed_contract_file: '', approve: '0').where.not(otp: nil)

    sales_contracts.each do |sales_contract|
      # === Branch: otp_date presence ===
      otp_date_present = sales_contract.otp_date.present?
      unless otp_date_present
        next
      end

      # === Branch: alternate-day check from otp_date ===
      days_since_otp = (Date.today - sales_contract.otp_date.to_date).to_i
      alternate_day_match = days_since_otp > 0 && days_since_otp.odd?
      unless alternate_day_match
        next
      end

      # === Branch: transaction.company_id presence ===
      company_id = sales_contract.try(:transaction).try(:company_id)
      next unless company_id

      company = Company.find_by(id: company_id)
      next unless company

      users = company.users.otp_generated

      users.each do |user|
        user_company = company
        company_type = user_company.try(:bussiness_type)
        count_threshold = 100000000
        u_bid = sales_contract.user_bid
        preference = sales_contract.preference

        # === Per-user logger ===
        logger = MongoNotificationLogger.new(
          notification_type: "UploadSignedSalesContract",
          meta: {
            user_id: user.id,
            user_name: user.name,
            company_id: user_company&.id,
            company_name: user_company&.name,
            company_type: company_type,
            sales_contract_id: sales_contract.id,
            sales_contract_number: sales_contract.contract_number,
            transaction_id: sales_contract.transaction_id,
            container_id: sales_contract.container_id
          }
        )

        # Log the SQL filter that selected this sales_contract
        logger.log_data_extraction(source: "SalesContract.where", field: "filter", value: { signed_contract_file: '', approve: '0', otp_not_nil: true }, description: "Filter: signed_contract_file empty, approve='0', otp present")

        logger.log_data_extraction(source: "sales_contract", field: "id", value: sales_contract.id)
        logger.log_data_extraction(source: "sales_contract", field: "contract_number", value: sales_contract.contract_number)
        logger.log_data_extraction(source: "sales_contract", field: "otp_date", value: sales_contract.otp_date)
        logger.log_data_extraction(source: "sales_contract", field: "signed_contract_file", value: sales_contract.signed_contract_file, description: "Should be empty if signature still pending")
        logger.log_data_extraction(source: "sales_contract", field: "approve", value: sales_contract.approve, description: "Should be '0' if not yet approved")

        # === Re-evaluate guard conditions on this logger ===
        logger.evaluate_condition(:upload_eligibility, name: "otp_date_present", actual: otp_date_present, expected: true, description: "OTP date must be set on sales contract.", extra: { variables: { "sales_contract.otp_date" => sales_contract.otp_date, "sales_contract.otp_date.present?" => otp_date_present } })
        logger.evaluate_condition(:upload_eligibility, name: "alternate_day_match", actual: alternate_day_match, expected: true, description: "Trigger only on alternate (odd) days from OTP date — days_since_otp must be > 0 and odd.", extra: { variables: { "Date.today" => Date.today.to_s, "sales_contract.otp_date" => sales_contract.otp_date.to_s, "days_since_otp" => days_since_otp, "days_since_otp > 0" => days_since_otp > 0, "days_since_otp.odd?" => days_since_otp.odd? } })
        logger.evaluate_condition(:upload_eligibility, name: "transaction_company_present", actual: company_id.present?, expected: true, description: "sales_contract.transaction.company_id must exist.", extra: { variables: { "sales_contract.try(:transaction).try(:company_id)" => company_id } })
        logger.evaluate_condition(:upload_eligibility, name: "company_record_found", actual: company.present?, expected: true, description: "Company record must be found.", extra: { variables: { "Company.find_by(id: ...)" => company.present?, "company.id" => company.id } })

        eligibility_met = otp_date_present && alternate_day_match && company_id.present? && company.present?
        logger.finalize_group(:upload_eligibility, triggered: eligibility_met)

        # Log derived data
        logger.log_data_extraction(source: "sales_contract.user_bid", field: "bid_quantity", value: u_bid.bid_quantity)
        logger.log_data_extraction(source: "sales_contract.user_bid", field: "bid_amount", value: u_bid.bid_amount)
        logger.log_data_extraction(source: "sales_contract.preference", field: "name", value: preference.name)
        logger.log_data_extraction(source: "sales_contract", field: "modified", value: sales_contract.modified, description: "Used as purchase_date")

        logger.set_computed(:days_since_otp, days_since_otp)
        logger.set_computed(:alternate_day_match, alternate_day_match)
        logger.set_computed(:user_company_present, user_company.present?)
        logger.set_computed(:company_type, company_type)

        dynamic_vars = {'user_name' => user.name, 'app_link' => ENV["buyer_app_store_url"], 'qty' => u_bid.bid_quantity, 'product' => preference.name, 'purchase_date' => sales_contract.modified.strftime("%d %B, %Y"), 'sales_contract_number' => sales_contract.contract_number}
        logger.set_computed(:dynamic_vars, dynamic_vars)

        # === Branch: user_company gate ===
        has_user_company = user_company.present?
        logger.log_branch(
          path: "user_company_presence",
          condition_expression: "user_company.present?",
          result: has_user_company,
          branch_taken: has_user_company ? "send_notifications" : "skip_notifications",
          reason: has_user_company ? "User has a company — proceeding to send notifications" : "User has no company — notifications gated by user_company check would not fire",
          context: { user_id: user.id, user_company_id: user_company&.id }
        )

        # if (user_company && (["tuesday", "thursday"].include?(DateTime.now.strftime("%A").downcase)))
        # if (user_company)
        #   # SmsHelper.construct_conditional_sms("UploadSignedSalesContractSms", "SMS", "buyer", user, company_type, count_threshold, dynamic_vars)
        # end
        logger.log_notification(channel: "SMS", template: "UploadSignedSalesContractSms", sent: false, reason: "Commented out in source", dynamic_vars: nil)

        # if (user_company && (["monday", "wednesday", "friday"].include?(DateTime.now.strftime("%A").downcase)))
        if (user_company)
          EmailHelper.construct_conditional_email("UploadSignedSalesContractEmail", "Email", "buyer", user, company_type, count_threshold, dynamic_vars)
          logger.log_notification(channel: "Email", template: "UploadSignedSalesContractEmail", sent: true, dynamic_vars: dynamic_vars)

          EmailHelper.construct_conditional_inapp_email("UploadSignedSalesContractEmail", "Email", "buyer", user, company_type, count_threshold, dynamic_vars)
          logger.log_notification(channel: "InAppEmail", template: "UploadSignedSalesContractEmail", sent: true, dynamic_vars: dynamic_vars)
        else
          logger.log_notification(channel: "Email", template: "UploadSignedSalesContractEmail", sent: false, reason: "user_company not present")
          logger.log_notification(channel: "InAppEmail", template: "UploadSignedSalesContractEmail", sent: false, reason: "user_company not present")
        end

        # if (user_company && (["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"].include?(DateTime.now.strftime("%A").downcase)))
        if (user_company)
          PushHelper.construct_conditional_push("UploadSignedSalesContractPush", "Push", "buyer", user, company_type, count_threshold, dynamic_vars)
          logger.log_notification(channel: "Push", template: "UploadSignedSalesContractPush", sent: true, dynamic_vars: dynamic_vars)
        else
          logger.log_notification(channel: "Push", template: "UploadSignedSalesContractPush", sent: false, reason: "user_company not present")
        end

        # if (user_company && (["tuesday", "thursday"].include?(DateTime.now.strftime("%A").downcase)))
        if (user_company)
          whatsapp_dynamic_vars = [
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
            },
            {
              "type": "text",
              "text": Vw::MmOffer.negotiation_price_to_buyer_from_vendor(user.id, sales_contract.organizationId, sales_contract.bid.id, u_bid.bid_amount)
            }
          ]
          button_1 = "uploadsalescontract&transaction_id=#{sales_contract.transaction_id}&salescontract_id=#{sales_contract.id}&container_id=#{sales_contract.container_id}"
          button_2 = nil
          WhatsappHelper.construct_conditional_whatsapp("UploadSignedSalesContractWhatsapp", "Whatsapp", "buyer", user, company_type, count_threshold, whatsapp_dynamic_vars, button_1, button_2)
          logger.log_notification(channel: "Whatsapp", template: "UploadSignedSalesContractWhatsapp", sent: true, dynamic_vars: { whatsapp_dynamic_vars: whatsapp_dynamic_vars, button_1: button_1 })
        else
          logger.log_notification(channel: "Whatsapp", template: "UploadSignedSalesContractWhatsapp", sent: false, reason: "user_company not present")
        end

        logger.set_decision(
          pending_triggered: eligibility_met && has_user_company,
          reminder_triggered: false,
          summary: "UploadSignedSalesContract for sales_contract=#{sales_contract.contract_number}, user_id=#{user.id}. eligibility_met=#{eligibility_met}, user_company=#{has_user_company}.",
          condition_variables: {
            "user.id" => user.id,
            "user_company.present?" => has_user_company,
            "company_type" => company_type,
            "sales_contract.id" => sales_contract.id,
            "sales_contract.contract_number" => sales_contract.contract_number,
            "days_since_otp" => days_since_otp,
            "alternate_day_match" => alternate_day_match
          }
        )

        logger.save
      end
      # rescue Exception => e
      #
      # end

    end
  end
end
