class WhatsappHelper
  def self.construct_conditional_whatsapp(communication_identifier, communication_type, user_type, user, company_type, count_threshold, dynamic_vars=nil, button_1, button_2)
    phone = (Rails.env == "development") ? "919836157098" : user.phone.gsub(/\D/, '')


    # communication_send_condition_and_count = CommunicationSendConditionAndCount.find_or_initialize_by(
    #   communication_identifier: communication_identifier,
    #   communication_type: communication_type,
    #   user_type: user_type,
    #   user_id: user.id
    # )

    # # it should send only once to the user
    # if communication_send_condition_and_count.message_sent_count > count_threshold
    #   communication_send_condition_and_count.update(limit_reached: true)
    # else
      communication_content = AutoCommunicationContent.find_by(
        communication_identifier: communication_identifier,
        communication_type: communication_type,
        user_type: user_type
      )

      unless communication_content
        Rails.logger.warn "[WhatsappHelper] No content found for #{communication_identifier}/#{communication_type}/#{user_type}. Skipping."
        return
      end

      msg_payload = JSON.parse(communication_content.content)
      msg_payload["to"] = phone
      msg_payload["template"]["name"] = communication_content.template_id
      # msg_payload["template"]["components"] << {
      #   "type": "header"
      # }

      # Check if a header already exists in components
      has_header = msg_payload["template"]["components"].any? { |c| c["type"] == "header" }

      # Add header only if it's not already present
      unless has_header
        msg_payload["template"]["components"] << {
          "type": "header"
        }
      end

      msg_payload["template"]["components"] << {
        "type": "body",
        "parameters": dynamic_vars
      }

      if button_1
        msg_payload["template"]["components"] << {
          "type": "button",
          "sub_type": "url",
          "index": "0",
          "parameters": [
            {
              "type": "text",
              "text": button_1
            }
          ]
        }
      end

      # msg_payload["template"]["components"] << {
      #   "type": "button",
      #   "sub_type": "url",
      #   "index": "1",
      #   "parameters": [
      #     {
      #       "type": "text",
      #       "text": button_2
      #     }
      #   ]
      # }


      # if communication_content.dynamic?
      #   msg_payload = Liquid::Template.parse(communication_content.content).render(dynamic_vars)
      # else
      #   msg_payload = communication_content.content
      # end


      # communication_send_condition_and_count.update(message_sent_count: communication_send_condition_and_count.message_sent_count + 1)
      puts "Sent Notification Whatsapp to user: #{user.name}, #{phone} #{JSON.generate(msg_payload)}"

      # Send Whatsapp
      NotificationWhatsapp.deliver(user, phone, JSON.generate(msg_payload), communication_identifier, communication_content.notification_time, communication_content.send_with_other, communication_content.allow_multiple_notification, template_id: communication_content.template_id, header: communication_content.header)
    # end

  end
end
