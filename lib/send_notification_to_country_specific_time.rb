class SendNotificationToCountrySpecificTime
  # Call these methods every hours
  def self.deliver_sms
    # =================================================================================================================================
    # Deliver all other notifications to vendors and buyers at 3 PM to their local time
    # =================================================================================================================================
    puts "=============================================================================="
    puts "Executing SendNotificationToCountrySpecificTime at #{Time.now}"
    puts "=============================================================================="
          # matched_time_zones = TZInfo::Timezone.all.select { |tz| [14].include?(tz.now.hour) }.map { |tz| tz.identifier }
          # user_timezone_communications_default_time = UserTimezoneCommunication.where(
          #   timezone: matched_time_zones.uniq,
          #   sent: false,
          #   send_with_other: false,
          #   notification_time: nil
          # )

          # user_timezone_communications_default_time.each do |tz_communication|
          #   send_communication(tz_communication)

          #   # Other communications of same user in the same communication channel
          #   other_user_timezone_communications = UserTimezoneCommunication.where(
          #     communication_type: tz_communication.communication_type,
          #     user_id: tz_communication.user_id,
          #     sent: false,
          #     send_with_other: false
          #   )
          #   other_user_timezone_communications.delete_all
          # end

    # Timezone time specific communication
    all_time_zones = TZInfo::Timezone.all
    all_time_zones_uniq = (all_time_zones.map {|t| {tz_name: t.identifier, tz_hour: t.now.hour}}).uniq
    all_time_zones_uniq.each do |tz|
      timezone_name = tz[:tz_name]
      time_hr_now = tz[:tz_hour]
      user_timezone_communications_specific_time = UserTimezoneCommunication.where(
        timezone: timezone_name,
        sent: false,
        notification_time: time_hr_now
      )
      user_timezone_communications_specific_time.find_each(batch_size: 100) do |tz_communication|
        begin
          UserTimezoneCommunication.transaction do
            # Lock the record and re-check if it's still unsent
            locked_communication = UserTimezoneCommunication.lock.find_by(
              id: tz_communication.id,
              sent: false
            )
            
            if locked_communication
              # Mark as sent immediately to prevent duplicate processing
              locked_communication.update!(sent: true, sent_at: Time.now)
              send_communication(locked_communication)
            end
          end
        rescue => e
          puts "=============================================================================="
          puts "Error processing notification. #{tz_communication.attributes}"
          puts "Error: #{e.message}"
          puts "=============================================================================="
          # Transaction automatically rolled back, record remains unsent
        end
      end
    end
    # method end here
  end

  def self.send_communication(tz_communication)
      puts "=============================================================================="
      puts "Executing Timezone communication object #{tz_communication.attributes}"
      puts "=============================================================================="

      # Skip communication if it's Sunday in the user's timezone
      if is_sunday_in_timezone?(tz_communication.timezone)
        puts "Skipping communication - it's Sunday in timezone: #{tz_communication.timezone}. Deleting record #{tz_communication.id}."
        tz_communication.destroy
        return
      end

      user = User.find_by(id: tz_communication.user_id)
      unless user
        puts "Skipping communication - User #{tz_communication.user_id} not found. Destroying record #{tz_communication.id}."
        tz_communication.destroy
        return
      end

      auto_communication_preferences = user.auto_communication_preferences.find_by(active: true, communication_identifier: tz_communication.communication_identifier, communication_type: tz_communication.communication_type)
      unless auto_communication_preferences
        puts "Skipping communication - no active preference for #{tz_communication.communication_identifier} (#{tz_communication.communication_type}). Deleting record #{tz_communication.id}."
        tz_communication.destroy
        return
      end
      if auto_communication_preferences
        if (tz_communication.communication_type == "EMAIL") && (tz_communication.business_type == "import") && (user.email_enabled == true)
          begin
            UserMailer.with(
            name_of_user: tz_communication.name,
            mail_address_email: tz_communication.email,
            subject: tz_communication.subject,
            content_body: tz_communication.message,
            business_type: tz_communication.business_type,
            new_email_layout: tz_communication.new_email_layout,
            communication_identifier: tz_communication.communication_identifier
            ).notification_email.deliver_now

            user.sent_notifications.create(
            user_name: user.name,
            communication_channel: tz_communication.email,
            sent_notification_type: "Email",
            sent_notification_identifier: tz_communication.communication_identifier,
            sent_notification_subject: tz_communication.subject,
            sent_notification_content: tz_communication.message,
            sent_at: Time.now
            )
          rescue StandardError => e
            puts "Error sending EMAIL (import) for record #{tz_communication.id}: #{e.message}"
            puts e.backtrace&.first(3)&.join("\n")
          end
        elsif (tz_communication.communication_type == "EMAIL") && (tz_communication.business_type == "export") && (user.email_enabled == true)
          begin
            VendorMailer.with(
            name_of_user: tz_communication.name,
            mail_address_email: tz_communication.email,
            subject: tz_communication.subject,
            content_body: tz_communication.message,
            business_type: tz_communication.business_type,
            new_email_layout: tz_communication.new_email_layout,
            communication_identifier: tz_communication.communication_identifier
            ).notification_email.deliver_now

            user.sent_notifications.create(
            user_name: user.name,
            communication_channel: tz_communication.email,
            sent_notification_type: "Email",
            sent_notification_identifier: tz_communication.communication_identifier,
            sent_notification_subject: tz_communication.subject,
            sent_notification_content: tz_communication.message,
            sent_at: Time.now
            )
          rescue StandardError => e
            puts "Error sending EMAIL (export) for record #{tz_communication.id}: #{e.message}"
            puts e.backtrace&.first(3)&.join("\n")
          end
        elsif tz_communication.communication_type == "SMS" && user.sms_enabled == true
          begin
            from_sms = tz_communication.header || 'METLMN'
            dlt_te_id = tz_communication.template_id
            if ["IN","India","india","INDIA"].include?(tz_communication.country_code)
              system("curl --request POST --url https://api.msg91.com/api/v2/sendsms?DLT_TE_ID=#{dlt_te_id} --header 'authkey: 313870AYzsZeRx2plc5e23f2b3P1' --header 'content-type: application/json' --data '{ \"DLT_TE_ID\": \"#{dlt_te_id}\", \"sender\": \"#{from_sms}\", \"route\": \"4\", \"short_url\": \"1\", \"sms\": [ { \"message\": \"#{CGI.escape(tz_communication.message)}\", \"to\": [ \"#{tz_communication.phone}\" ] } ] }'")
            else
              system("curl -X POST  https://rest.nexmo.com/sms/json -d api_key=5421e7b2 -d api_secret=6Aff24cab71a462dad73c1 -d to='#{tz_communication.phone}' -d from='#{from_sms}' -d text='#{tz_communication.message}'")
            end
            # system("curl -X POST  https://rest.nexmo.com/sms/json -d api_key=5421e7b2 -d api_secret=sOy0RCTJzeYElRWy -d to='#{tz_communication.phone}' -d from='#{from_sms}' -d text='#{tz_communication.message}'")
            user.sent_notifications.create(
            user_name: user.name,
            communication_channel: tz_communication.phone,
            sent_notification_type: "SMS",
            sent_notification_identifier: tz_communication.communication_identifier,
            sent_notification_content: tz_communication.message,
            sent_at: Time.now
            )
          rescue StandardError => e
            puts "Error sending SMS for record #{tz_communication.id}: #{e.message}"
            puts e.backtrace&.first(3)&.join("\n")
          end
        elsif tz_communication.communication_type == "PUSH"
          begin
            user.send_push_now(tz_communication.message)
            user.sent_notifications.create(
            user_name: user.name,
            communication_channel: tz_communication.phone,
            sent_notification_type: "Push",
            sent_notification_identifier: tz_communication.communication_identifier,
            sent_notification_content: tz_communication.message,
            sent_at: Time.now
            )
          rescue StandardError => e
            puts "Error sending PUSH for record #{tz_communication.id}: #{e.message}"
            puts e.backtrace&.first(3)&.join("\n")
          end
        elsif tz_communication.communication_type == "WHATSAPP" && user.whatsapp == true
          begin
            url = ENV['META_URL']
            api_password = ENV['META_ACCESS_TOKEN']
            payload = JSON.parse(tz_communication.message)
            headers = {
              accept: :json,
              content_type: :json,
              'X-AiSensy-Project-API-Pwd': api_password
            }
            puts "curl executing whatsapp ------------------------------------------------------------------"
            puts "URL: #{url}"
            puts "Headers: #{headers.to_json}"
            puts "Payload: #{payload.to_json}"
            puts "Equivalent curl command:"
            puts "curl --location '#{url}' \\"
            puts "--header 'Accept: application/json' \\"
            puts "--header 'Content-Type: application/json' \\"
            puts "--header 'X-AiSensy-Project-API-Pwd: #{api_password}' \\"
            puts "--data '#{JSON.generate(payload)}'"
            puts "curl executing whatsapp ------------------------------------------------------------------"
            response = RestClient.post(url, JSON.generate(payload), headers)
            puts "curl response whatsapp ------------------------------------------------------------------"
            puts "Response Status: #{response.code}"
            puts "Response Body: #{response.body}"
            puts "curl response whatsapp ------------------------------------------------------------------"
            response_json = JSON.parse(response)
            message_id = response_json.dig("messages", 0, "id")
            message_status = response_json.dig("messages", 0, "message_status")
            user.sent_notifications.create(
            user_name: user.name,
            communication_channel: tz_communication.phone,
            sent_notification_type: "Whatsapp",
            sent_notification_identifier: tz_communication.communication_identifier,
            sent_notification_content: tz_communication.message,
            sent_at: Time.now,
            message_id: message_id,
            message_status: message_status
            )
          rescue JSON::ParserError => e
            puts "Error parsing WhatsApp message/response JSON for record #{tz_communication.id}: #{e.message}"
            puts e.backtrace&.first(3)&.join("\n")
          rescue RestClient::ExceptionWithResponse => e
            puts "WhatsApp API error for record #{tz_communication.id}: HTTP #{e.response&.code} - #{e.response&.body}"
            puts e.backtrace&.first(3)&.join("\n")
          rescue StandardError => e
            puts "Error sending WHATSAPP for record #{tz_communication.id}: #{e.message}"
            puts e.backtrace&.first(3)&.join("\n")
          end
        end

        # sent flag already updated before sending to prevent duplicates
      end
  end

  private

  def self.is_sunday_in_timezone?(timezone_name)
    begin
      timezone = TZInfo::Timezone.get(timezone_name)
      current_time_in_tz = timezone.now
      current_time_in_tz.sunday?
    rescue TZInfo::InvalidTimezoneIdentifier
      puts "Invalid timezone: #{timezone_name}"
      false
    end
  end
end
