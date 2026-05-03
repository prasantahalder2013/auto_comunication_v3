class Tm::EtaChange
  def self.perform
    puts "performing EtaChange Email,SMS,Push job."

    buyers = User.activated_buyers
  end

  def self.changed(user_id, qty, product, purchase_date, sales_contract_number, container_number, eta_date)
    user = User.find(user_id)
    user_company = user.company
    company_type = user_company.try(:bussiness_type)
    count_threshold = 100000000

    logger = MongoNotificationLogger.new(
      notification_type: "EtaChange",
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

    # === Log input arguments ===
    logger.log_data_extraction(source: "method_args", field: "user_id", value: user_id, description: "User ID passed to changed callback")
    logger.log_data_extraction(source: "method_args", field: "qty", value: qty, description: "Bid quantity")
    logger.log_data_extraction(source: "method_args", field: "product", value: product, description: "Product name")
    logger.log_data_extraction(source: "method_args", field: "purchase_date", value: purchase_date, description: "Purchase date")
    logger.log_data_extraction(source: "method_args", field: "sales_contract_number", value: sales_contract_number, description: "Sales contract number")
    logger.log_data_extraction(source: "method_args", field: "container_number", value: container_number, description: "Container number")
    logger.log_data_extraction(source: "method_args", field: "eta_date", value: eta_date, description: "Updated ETA date")

    logger.log_data_extraction(source: "User.find", field: "name", value: user.name, description: "Loaded user record by id=#{user_id}")
    logger.log_data_extraction(source: "user.company", field: "id", value: user_company&.id, description: "User's company")
    logger.log_data_extraction(source: "user_company.bussiness_type", field: "value", value: company_type, description: "Company business type")

    eta_date_list = [{
      'qty' => qty,
      'product' => product,
      'purchase_date' => purchase_date,
      'sales_contract_number' => sales_contract_number,
      'container_number' => container_number,
      'eta_date' => eta_date
    }]

    logger.set_computed(:eta_date_list, eta_date_list)
    logger.set_computed(:eta_date_list_size, eta_date_list.size)
    logger.set_computed(:user_company_present, user_company.present?)
    logger.set_computed(:company_type, company_type)
    logger.set_computed(:count_threshold, count_threshold)

    # === Branch: user_company presence ===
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
    # SmsHelper.construct_conditional_sms("EtaChangeSms", "SMS", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "eta_date_list" => eta_date_list})
    logger.log_notification(channel: "SMS", template: "EtaChangeSms", sent: false, reason: "Commented out in source", dynamic_vars: nil)

    EmailHelper.construct_conditional_email("EtaChangeEmail", "Email", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "eta_date_list" => eta_date_list})
    logger.log_notification(channel: "Email", template: "EtaChangeEmail", sent: true, dynamic_vars: { eta_date_list: eta_date_list })

    EmailHelper.construct_conditional_inapp_email("EtaChangeEmail", "Email", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "eta_date_list" => eta_date_list})
    logger.log_notification(channel: "InAppEmail", template: "EtaChangeEmail", sent: true, dynamic_vars: { eta_date_list: eta_date_list })

    PushHelper.construct_conditional_push("EtaChangePush", "Push", "buyer", user, company_type, count_threshold, {"user_name" => user.name, "app_link" => ENV["buyer_app_store_url"], "eta_date_list" => eta_date_list})
    logger.log_notification(channel: "Push", template: "EtaChangePush", sent: true, dynamic_vars: { eta_date_list: eta_date_list })

    logger.set_decision(
      pending_triggered: true,
      reminder_triggered: false,
      summary: "EtaChange callback fired for user_id=#{user.id}, sales_contract=#{sales_contract_number}. Email, InAppEmail, Push dispatched (SMS commented out).",
      condition_variables: {
        "user.id" => user.id,
        "user_company.present?" => has_user_company,
        "company_type" => company_type,
        "sales_contract_number" => sales_contract_number,
        "container_number" => container_number,
        "eta_date" => eta_date
      }
    )

    logger.save

    # eta_date_list.each do |cutoff_date_list_item|
    #   # Please note that the Estimated Time of Arrival (ETA) for Container(s) {{container number1, container number2, container number 3}}
    #   # has changed to {new ETA}. Reference: BL - {{BL Number}} Sales Contract - {{sales contract number}}
    #   # Product - {{subcategoryproductname}} Quantity Loaded - {{actual quantity of all containers in that BL}}
    #   # MT Number of Container in Draft BL - {{number of container in that draft BL}}

    #   sales_contract = SalesContract.find_by(contract_number: cutoff_date_list_item["sales_contract_number"])
    #   preference = sales_contract.preference
    #   transaction = = Transaction.find(sales_contract.transaction_id)
    #   transaction_id = transaction.id
    #   invoice = Invoice.find_by(transaction_id: transaction.id)
    #   containers = invoice.invoice_containers
    #   shipping = Shipping.find_by(invoice_id: invoice.id)

    #   container_numbers = (containers.map { |c| c.container_number }).join(", ")
    #   eta = cutoff_date_list_item[:eta_date]
    #   bl_number = invoice.bill_of_loading_number
    #   sales_contract_number = cutoff_date_list_item["sales_contract_number"]
    #   sub_category_product_name = cutoff_date_list_item["product"]
    #   actual_quantity_of_all_containers_in_that_bl = cutoff_date_list_item["qty"]
    #   number_of_container_in_that_draft_bl = containers.length
    #   shipping_id = shipping.id
    #   container_id = containers.first.try(:id)

    #   whatsapp_dynamic_vars = [
    #     {
    #       "type": "text",
    #       "text": eta
    #     },
    #     {
    #       "type": "text",
    #       "text": bl_number
    #     },
    #     {
    #       "type": "text",
    #       "text": sales_contract_number
    #     },
    #     {
    #       "type": "text",
    #       "text": sub_category_product_name
    #     },
    #     {
    #       "type": "text",
    #       "text": actual_quantity_of_all_containers_in_that_bl
    #     },
    #     {
    #       "type": "text",
    #       "text": number_of_container_in_that_draft_bl
    #     }
    #   ]
    #   button_1 = "shippingdetails&shipping_id=#{shipping_id}&container_id=#{container_id}&transaction_id=#{transaction_id}"
    #   button_2 = nil
    #   WhatsappHelper.construct_conditional_whatsapp("EtaAvailableWhatsapp", "Whatsapp", "buyer", user, company_type, count_threshold, whatsapp_dynamic_vars, button_1, button_2)
    # end

  end
end
