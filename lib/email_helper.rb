class EmailHelper
  def self.construct_conditional_email(communication_identifier, communication_type, user_type, user, company_type, count_threshold, dynamic_vars=nil)
    mail_address_email = (Rails.env == "development") ? "haveji4@mewamundy.com" : user.email

    communication_send_condition_and_count = CommunicationSendConditionAndCount.find_or_initialize_by(
      communication_identifier: communication_identifier,
      communication_type: communication_type,
      user_type: user_type,
      user_id: user.id
    )

    communication_send_condition_and_count.message_sent_count  = 0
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
        msg_email = Liquid::Template.parse(communication_content.content).render(dynamic_vars)
        email_subject = Liquid::Template.parse(communication_content.subject).render(dynamic_vars)
      else
        msg_email = communication_content.content
        email_subject = communication_content.subject
      end


      communication_send_condition_and_count.update(message_sent_count: communication_send_condition_and_count.message_sent_count + 1)
      puts "Sent Notification Email to user: #{user.name}, #{mail_address_email} #{msg_email}"
      # Send Email
      NotificationEmail.deliver(user, mail_address_email, email_subject, msg_email, company_type, user.name, true, communication_identifier, communication_content.notification_time, communication_content.send_with_other, communication_content.allow_multiple_notification)
    end

  end


  def self.construct_conditional_email_and_deliver_now(communication_identifier, communication_type, user_type, customer_email, customer_name, company_type, count_threshold, dynamic_vars=nil)
    mail_address_email = (Rails.env == "development") ? "haveji4@mewamundy.com" : customer_email


      communication_content = AutoCommunicationContent.find_by(
        communication_identifier: communication_identifier,
        communication_type: communication_type,
        user_type: user_type
      )
      if communication_content.dynamic?
        msg_email = Liquid::Template.parse(communication_content.content).render(dynamic_vars)
        email_subject = Liquid::Template.parse(communication_content.subject).render(dynamic_vars)
      else
        msg_email = communication_content.content
        email_subject = communication_content.subject
      end


      UserMailer.with(
        name_of_user: customer_name,
        mail_address_email: customer_email,
        subject: email_subject,
        content_body: msg_email,
        business_type: user_type,
        new_email_layout: true,
        communication_identifier: communication_content.communication_identifier
      ).notification_email.deliver_now

        SentNotification.create(
          user_id: 0,
          user_name: customer_name,
          communication_channel: customer_email,
          sent_notification_type: "Email",
          sent_notification_identifier: communication_content.communication_identifier,
          sent_notification_subject: email_subject,
          sent_notification_content: msg_email,
          sent_at: Time.now
        )
  end

  def self.construct_conditional_inapp_email(communication_identifier, communication_type, user_type, user, company_type, count_threshold, dynamic_vars=nil)
    communication_content = AutoCommunicationContent.find_by(
      communication_identifier: communication_identifier,
      communication_type: communication_type,
      user_type: user_type
    )

    msg_email = Liquid::Template.parse(communication_content.vanila_content).render(dynamic_vars)
    email_subject = Liquid::Template.parse(communication_content.subject).render(dynamic_vars)

    InAppEmail.new("Other", company_type, email_subject, msg_email, user).deliver
  end
end
