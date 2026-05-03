class NotificationEmail
  def self.deliver(user, email, subject, body, company_type, user_name, new_email_layout=false, communication_identifier="", notification_time, send_with_other, allow_multiple_notification)
    country_name = user.country.try(:name) || 'India'
    if country_name
      zone_identifier = UserTimezoneCommunication.get_zone_identifier(country_name)

      # user_matched_time_zones = ActiveSupport::TimeZone.all.select { |tz| [15].include?(tz.now.hour) }.map { |tz| tz.tzinfo.name }

      # At a time only keep one communication of a specific type like email, sms, push
      # Other communications of same user in the same communication channel
      if !allow_multiple_notification
        other_user_timezone_communications = UserTimezoneCommunication.where(
          communication_type: "EMAIL",
          user_id: user.id,
          sent: false,
          communication_identifier: communication_identifier
        )
        other_user_timezone_communications.delete_all
      end


      UserTimezoneCommunication.create(
        communication_type: "EMAIL",
        name: user_name,
        business_type: company_type,
        user_id: user.id,
        subject: subject,
        email: email,
        message: body,
        country: country_name,
        country_code: country_name,
        timezone: zone_identifier,
        new_email_layout: new_email_layout,
        communication_identifier: communication_identifier,
        notification_time: notification_time,
        send_with_other: send_with_other
      )
    end
  end
end

# UserMailer.with(name_of_user: user.name, mail_address_email: mail_address_email, subject: subject_email, content_body: msg_email, business_type: company_type).notification_email.deliver_now
