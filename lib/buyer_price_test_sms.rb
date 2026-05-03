class BuyerPriceTestSms
  def self.deliver_sms
    # =================================================================================================================================
    # Deliver price and offer price notifications to buyers
    # =================================================================================================================================
    puts "Running SendNotificationBuyerToCountrySpecificTime at=================#{Time.now}"
        
    # BUYER_OFFERS_AVAILABLE
    # buyer_matched_time_zones = ActiveSupport::TimeZone.all.select { |tz| [15].include?(tz.now.hour) }.map { |tz| tz.tzinfo.name }
    # buyer_matched_time_zones = ActiveSupport::TimeZone.all.select { |tz| ([8,9,10,11,20,21,22,23].include?(tz.now.hour) && ["MONDAY","TUESDAY","WEDNESDAY","THURSDAY","FRIDAY","SATURDAY","SUNDAY"].include?(tz.now.strftime("%^A"))) }.map { |tz| tz.tzinfo.name }
    buyer_matched_time_zones = TZInfo::Timezone.all.select { |tz| ([8,9,10,11,20,21,22,23].include?(tz.now.hour) && ["MONDAY","TUESDAY","WEDNESDAY","THURSDAY","FRIDAY","SATURDAY","SUNDAY"].include?(tz.now.strftime("%^A"))) }.map { |tz| tz.identifier }
    buyer_price_notifications = PriceNotification.where(timezone: buyer_matched_time_zones.uniq, notification_type: "BUYER_OFFERS_AVAILABLE")
    
    buyer_price_notifications.each do |p|
      puts "==============================================================================="
      puts "Sending SMS to ================== #{p.id}, #{p.phone}, #{p.name}"
      puts "==============================================================================="
      
      if (p.user && p.user.offer_and_requirement_price_notification)
        # Send SMS
        phone_sms = (p.phone.gsub(/[^0-9]/, '') if p.phone)
        from_sms = 'METLMN'    
        msg_sms = p.message_to_be_sent  
        if ["91", 91].include?(p.country_code_number)
          # system("curl --request POST --url https://api.msg91.com/api/v2/sendsms --header 'authkey: 313870AYzsZeRx2plc5e23f2b3P1' --header 'content-type: application/json' --data '{ \"sender\": \"#{from_sms}\", \"route\": \"4\", \"sms\": [ { \"message\": \"#{CGI.escape(msg_sms)}\", \"to\": [ \"#{phone_sms}\" ] } ] }'")
          puts "==============================================================================="
          puts "Sending SMS to ================== #{p.id}, #{p.phone}, #{p.name} Using MSG91"
          puts "==============================================================================="
        else
          # system("curl -X POST  https://rest.nexmo.com/sms/json -d api_key=5421e7b2 -d api_secret=sOy0RCTJzeYElRWy -d to='#{phone_sms}' -d from='#{from_sms}' -d text='#{msg_sms}'")
          puts "==============================================================================="
          puts "Sending SMS to ================== #{p.id}, #{p.phone}, #{p.name} Using NEXMO"
          puts "==============================================================================="
        end
        # p.destroy
      
        # Log the data to the db
        SentNotification.create(
          user_id: p.user_id,
          user_name: p.name,
          communication_channel: phone_sms,
          sent_notification_type: "SMS",
          sent_notification_content: msg_sms,
          sent_at: Time.now
        )   
      end      
    end    
  end
end

# /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''BuyerPriceTestSms.deliver_sms'\''' > /home/ubuntu/auto_comunication_to_user/log/BuyerPriceTestSms.log 2>&1