class PushHelper
  def self.construct_conditional_push(communication_identifier, communication_type, user_type, user, company_type, count_threshold, dynamic_vars=nil)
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
      user.send_push(msg_sms, communication_content) if msg_sms
    end
  end
end
