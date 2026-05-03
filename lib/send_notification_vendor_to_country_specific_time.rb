class SendNotificationVendorToCountrySpecificTime
  def self.deliver_sms
    # =================================================================================================================================
    # Deliver price and offer price notifications to vendors
    # =================================================================================================================================
    Rails.logger.info "Running SendNotificationVendorToCountrySpecificTime at=================#{Time.now}"
    
    # VENDOR_REQUIREMENTS_AVAILABLE
    # vendor_matched_time_zones = ActiveSupport::TimeZone.all.select { |tz| [11].include?(tz.now.hour) }.map { |tz| tz.tzinfo.name }
    vendor_matched_time_zones = TZInfo::Timezone.all.select { |tz| ([10,11,12].include?(tz.now.hour) && ["MONDAY","TUESDAY","WEDNESDAY","THURSDAY","FRIDAY"].include?(tz.now.strftime("%^A"))) }.map { |tz| tz.identifier }
    vendor_price_notifications = PriceNotification.where(timezone: vendor_matched_time_zones.uniq, notification_type: "VENDOR_REQUIREMENTS_AVAILABLE")
    
    vendor_price_notifications.each do |p|
      notifications_setting = p.try(:user).try(:notifications_setting)
      
      begin
        date_in_user_zone = Time.now.in_time_zone(p.timezone).to_date
      rescue Exception => e
        date_in_user_zone = nil
      end
      
      if notifications_setting.try(:daily_price_notification_sms) && date_in_user_zone
        unless p.last_sent_on == date_in_user_zone
          # Send SMS
          phone_sms = (p.phone.gsub(/[^0-9]/, '') if p.phone)
          from_sms = 'METLMN'    
          msg_sms = p.message_to_be_sent      
          if ["91", 91].include?(p.country_code_number)
            system("curl --request POST --url https://api.msg91.com/api/v2/sendsms --header 'authkey: 313870AYzsZeRx2plc5e23f2b3P1' --header 'content-type: application/json' --data '{ \"sender\": \"#{from_sms}\", \"route\": \"4\", \"sms\": [ { \"message\": \"#{CGI.escape(msg_sms)}\", \"to\": [ \"#{phone_sms}\" ] } ] }'")
          else
            system("curl -X POST  https://rest.nexmo.com/sms/json -d api_key=5421e7b2 -d api_secret=6Aff24cab71a462dad73c1 -d to='#{phone_sms}' -d from='#{from_sms}' -d text='#{msg_sms}'")        
          end        
          # system("curl -X POST  https://rest.nexmo.com/sms/json -d api_key=5421e7b2 -d api_secret=sOy0RCTJzeYElRWy -d to='#{phone_sms}' -d from='#{from_sms}' -d text='#{msg_sms}'")
          # p.destroy
        
          p.update(last_sent_on: date_in_user_zone)
      
          # Log the data to the db
          SentNotification.create(
            user_id: p.user_id,
            user_name: p.name,
            communication_channel: phone_sms,
            sent_notification_type: "SMS",
            sent_notification_identifier: "VENDOR_REQUIREMENTS_AVAILABLE",
            sent_notification_content: msg_sms,
            sent_at: Time.now
          )                     
        end
      end
    end
  end
end