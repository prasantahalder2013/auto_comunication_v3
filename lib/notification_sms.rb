class NotificationSms
  def self.deliver(user, phone_sms, from_sms, msg_sms, communication_identifier="", notification_time, send_with_other, template_id, header, allow_multiple_notification)
    country_name = user.country.try(:name)
    if country_name
      zone_identifier = UserTimezoneCommunication.get_zone_identifier(country_name)

      user_company = user.company
      company_type = user_company.try(:bussiness_type)

      # At a time only keep one communication of a specific type like email, sms, push
      # Other communications of same user in the same communication channel
      if !allow_multiple_notification
        other_user_timezone_communications = UserTimezoneCommunication.where(
          communication_type: "SMS",
          user_id: user.id,
          sent: false,
          communication_identifier: communication_identifier
        )
        other_user_timezone_communications.delete_all
      end

      UserTimezoneCommunication.create(
        communication_type: "SMS",
        name: user.name,
        business_type: company_type,
        user_id: user.id,
        message: msg_sms,
        phone: phone_sms,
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

# system("curl -X POST  https://rest.nexmo.com/sms/json -d api_key=5421e7b2 -d api_secret=sOy0RCTJzeYElRWy -d to='#{phone_sms}' -d from='#{from_sms}' -d text='#{msg_sms}'")
