class Tm::CutoffDateChange
  def self.perform
    puts "performing CutoffDateChange Email,SMS,Push job."

    buyers = User.activated_buyers
  end

  def self.changed(user_id, qty, product, purchase_date, sales_contract_number, container_number, cutoff_date)
    user = User.find(user_id)
    user_company = user.company
    company_type = user_company.try(:bussiness_type)
    count_threshold = 100000000

    logger = MongoNotificationLogger.new(
      notification_type: "CutoffDateChange",
      meta: {
        user_id: user.id,
        user_name: user.name,
        company_id: user_company&.id,
        company_name: user_company&.name,
        company_type: company_type,
        sales_contract_number: sales_contract_number,
        container_number: container_number
      }
    )

    # === Log input arguments as data extractions ===
    logger.log_data_extraction(source: "method_args", field: "user_id", value: user_id, description: "User ID passed to changed callback")
    logger.log_data_extraction(source: "method_args", field: "qty", value: qty, description: "Bid quantity")
    logger.log_data_extraction(source: "method_args", field: "product", value: product, description: "Product name")
    logger.log_data_extraction(source: "method_args", field: "purchase_date", value: purchase_date, description: "Purchase date")
    logger.log_data_extraction(source: "method_args", field: "sales_contract_number", value: sales_contract_number, description: "Sales contract number")
    logger.log_data_extraction(source: "method_args", field: "container_number", value: container_number, description: "Container number")
    logger.log_data_extraction(source: "method_args", field: "cutoff_date", value: cutoff_date, description: "Updated cutoff date")

    logger.log_data_extraction(source: "User.find", field: "name", value: user.name, description: "Loaded user record by id=#{user_id}")
    logger.log_data_extraction(source: "user.company", field: "id", value: user_company&.id, description: "User's company")
    logger.log_data_extraction(source: "user_company.bussiness_type", field: "value", value: company_type, description: "Company business type")

    cutoff_date_list = [{
      'qty' => qty,
      'product' => product,
      'purchase_date' => purchase_date,
      'sales_contract_number' => sales_contract_number,
      'container_number' => container_number,
      'cutoff_date' => cutoff_date
    }]

    logger.set_computed(:cutoff_date_list, cutoff_date_list)
    logger.set_computed(:cutoff_date_list_size, cutoff_date_list.size)
    logger.set_computed(:user_company_present, user_company.present?)
    logger.set_computed(:company_type, company_type)
    logger.set_computed(:count_threshold, count_threshold)

    # === Branch: user_company presence (gates all notifications) ===
    has_user_company = user_company.present?
    logger.log_branch(
      path: "user_company_presence",
      condition_expression: "user_company.present?",
      result: has_user_company,
      branch_taken: has_user_company ? "send_notifications" : "skip_notifications",
      reason: has_user_company ? "User has a company — proceeding to send notifications" : "User has no company — notifications gated by user_company check would not fire",
      context: { user_id: user.id, user_company_id: user_company&.id }
    )

    # === Notifications ===
    # SmsHelper.construct_conditional_sms("CutoffDateChangeSms", "SMS", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "cutoff_date_list" => cutoff_date_list})
    logger.log_notification(channel: "SMS", template: "CutoffDateChangeSms", sent: false, reason: "Commented out in source", dynamic_vars: nil)

    EmailHelper.construct_conditional_email("CutoffDateChangeEmail", "Email", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "cutoff_date_list" => cutoff_date_list})
    logger.log_notification(channel: "Email", template: "CutoffDateChangeEmail", sent: true, dynamic_vars: { cutoff_date_list: cutoff_date_list })

    EmailHelper.construct_conditional_inapp_email("CutoffDateChangeEmail", "Email", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "cutoff_date_list" => cutoff_date_list})
    logger.log_notification(channel: "InAppEmail", template: "CutoffDateChangeEmail", sent: true, dynamic_vars: { cutoff_date_list: cutoff_date_list })

    PushHelper.construct_conditional_push("CutoffDateChangePush", "Push", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "cutoff_date_list" => cutoff_date_list})
    logger.log_notification(channel: "Push", template: "CutoffDateChangePush", sent: true, dynamic_vars: { cutoff_date_list: cutoff_date_list })

    logger.set_decision(
      pending_triggered: true,
      reminder_triggered: false,
      summary: "CutoffDateChange callback fired for user_id=#{user.id}, sales_contract=#{sales_contract_number}. Email, InAppEmail, Push dispatched (SMS commented out).",
      condition_variables: {
        "user.id" => user.id,
        "user_company.present?" => has_user_company,
        "company_type" => company_type,
        "sales_contract_number" => sales_contract_number,
        "container_number" => container_number,
        "cutoff_date" => cutoff_date
      }
    )

    logger.save
  end
end
