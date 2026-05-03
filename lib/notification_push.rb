class NotificationPush
  def self.deliver(user, msg, os, token, communication_identifier="", notification_time, send_with_other, allow_multiple_notification)
    country_name = user.country.try(:name)
    if country_name
      zone_identifier = UserTimezoneCommunication.get_zone_identifier(country_name)

      user_company = user.company
      company_type = user_company.try(:bussiness_type)

      # At a time only keep one communication of a specific type like email, sms, push
      # Other communications of same user in the same communication channel
      if !allow_multiple_notification
        other_user_timezone_communications = UserTimezoneCommunication.where(
          communication_type: "PUSH",
          user_id: user.id,
          sent: false,
          communication_identifier: communication_identifier
        )
        other_user_timezone_communications.delete_all
      end

      UserTimezoneCommunication.create(
        communication_type: "PUSH",
        name: user.name,
        business_type: company_type,
        user_id: user.id,
        message: msg,
        country: country_name,
        country_code: country_name,
        timezone: zone_identifier,
        device_type: os,
        device_id: user.device_id,
        device_token: token,
        communication_identifier: communication_identifier,
        notification_time: notification_time,
        send_with_other: send_with_other
      )
    end
  end
end

# @user.send_push_now(msg)
