class NotificationWhatsapp
  def self.deliver(user, phone_number, payload, communication_identifier="", notification_time, send_with_other, allow_multiple_notification, template_id: nil, header: nil)
    country_name = user.country.try(:name)
    if country_name
      zone_identifier = UserTimezoneCommunication.get_zone_identifier(country_name)

      user_company = user.company
      company_type = user_company.try(:bussiness_type)

      # At a time only keep one communication of a specific type like email, sms, push
      # Other communications of same user in the same communication channel
      Rails.logger.info "NotificationWhatsapp: allow_multiple_notification=#{allow_multiple_notification.inspect} (#{allow_multiple_notification.class}), !allow_multiple_notification=#{(!allow_multiple_notification).inspect} → #{!allow_multiple_notification ? 'WILL DELETE old unsent records' : 'SKIP delete, keeping multiple'}"
      if !allow_multiple_notification
        other_user_timezone_communications = UserTimezoneCommunication.where(
          communication_type: "WHATSAPP",
          user_id: user.id,
          sent: false,
          communication_identifier: communication_identifier
        )
        other_user_timezone_communications.delete_all
      end


      UserTimezoneCommunication.create(
        communication_type: "WHATSAPP",
        name: user.name,
        business_type: company_type,
        user_id: user.id,
        message: payload,
        phone: phone_number,
        country: country_name,
        country_code: country_name,
        timezone: zone_identifier,
        communication_identifier: communication_identifier,
        notification_time: notification_time,
        send_with_other: send_with_other,
        template_id: template_id,
        header: header
      )
    end
  end
end

# UserMailer.with(name_of_user: user.name, mail_address_email: mail_address_email, subject: subject_email, content_body: msg_email, business_type: company_type).notification_email.deliver_now
