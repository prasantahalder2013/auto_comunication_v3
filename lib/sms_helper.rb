class SmsHelper
  def self.construct_conditional_sms(communication_identifier, communication_type, user_type, user, company_type, count_threshold, dynamic_vars=nil)
    phone_sms = (Rails.env == "development") ? '919836157098' : (user.phone.gsub(/[^0-9]/, '') if user.phone)
    from_sms = 'METLMN'

    communication_send_condition_and_count = CommunicationSendConditionAndCount.find_or_initialize_by(
      communication_identifier: communication_identifier,
      communication_type: communication_type,
      user_type: user_type,
      user_id: user.id
    )
    # it should send only once to the user
    if communication_send_condition_and_count.message_sent_count > count_threshold
      communication_send_condition_and_count.update(limit_reached: true)
    else

      communication_content = AutoCommunicationContent.find_by(
        communication_identifier: communication_identifier,
        communication_type: communication_type,
        user_type: user_type
      )

      if communication_content.dynamic?
        msg_sms = Liquid::Template.parse(communication_content.content).render(dynamic_vars)
      else
        msg_sms = communication_content.content
      end

      communication_send_condition_and_count.update(message_sent_count: communication_send_condition_and_count.message_sent_count + 1)
      NotificationSms.deliver(user, phone_sms, from_sms, msg_sms, communication_content.communication_identifier, communication_content.notification_time, communication_content.send_with_other, communication_content.template_id, communication_content.header, communication_content.allow_multiple_notification) if msg_sms
    end
  end

  def self.construct_conditional_sms_and_deliver_now(communication_identifier, communication_type, user_type, customer_phone, customer_name, company_type, count_threshold, dynamic_vars=nil)
    phone_sms = (Rails.env == "development") ? '919836157098' : (customer_phone.gsub(/[^0-9]/, '') if customer_phone)
    from_sms = 'METLMN'

    communication_content = AutoCommunicationContent.find_by(
      communication_identifier: communication_identifier,
      communication_type: communication_type,
      user_type: user_type
    )

    if communication_content.dynamic?
      msg_sms = Liquid::Template.parse(communication_content.content).render(dynamic_vars)
    else
      msg_sms = communication_content.content
    end

    from_sms = communication_content.header || 'METLMN'
    dlt_te_id = communication_content.template_id
    if phone_sms[0,2] == "91"
      Rails.logger.info("Sending using msg91")
      system("curl --request POST --url https://api.msg91.com/api/v2/sendsms?DLT_TE_ID=#{dlt_te_id} --header 'authkey: 313870AYzsZeRx2plc5e23f2b3P1' --header 'content-type: application/json' --data '{ \"DLT_TE_ID\": \"#{dlt_te_id}\", \"sender\": \"#{from_sms}\", \"route\": \"4\", \"sms\": [ { \"message\": \"#{CGI.escape(msg_sms)}\", \"to\": [ \"#{customer_phone}\" ] } ] }'")
    else
      if phone_sms[0,3] == "971"
        from_sms = 'METLMN-AD'
        Rails.logger.info("Sending using nexmo for UAE number")
        system("curl -X POST  https://rest.nexmo.com/sms/json -d content-id='#{dlt_te_id}' -d api_key=e1c84d39 -d api_secret=CCVxZX8HPmLThuyU -d to='#{phone_sms}' -d from='#{from_sms}' -d text='#{msg_sms}'")
      else
        Rails.logger.info("Sending using nexmo")
        system("curl -X POST  https://rest.nexmo.com/sms/json -d content-id='#{dlt_te_id}' -d api_key=5421e7b2 -d api_secret=6Aff24cab71a462dad73c1 -d to='#{phone_sms}' -d from='#{from_sms}' -d text='#{msg_sms}'")
      end
    end
    SentNotification.create(
      user_id: 0,
      user_name: customer_name,
      communication_channel: customer_phone,
      sent_notification_type: "SMS",
      sent_notification_identifier: communication_identifier,
      sent_notification_content: msg_sms,
      sent_at: Time.now
    )
    # NotificationSms.deliver(user, phone_sms, from_sms, msg_sms, communication_content.communication_identifier, communication_content.notification_time, communication_content.send_with_other, communication_content.template_id, communication_content.header) if msg_sms
  end
end
