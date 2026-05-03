class UpdateAppNotificationSms
  def self.perform
    puts "performing Notification To Update App Sms job."

    app_build_version = AppBuildVersion.first
    buyers = User.buyers
    vendors = User.vendors
    android_buyer_version = app_build_version.buyer_android_version
    android_vendor_version = app_build_version.vendor_android_version
    ios_buyer_version = app_build_version.buyer_iOs_version
    ios_vendor_version = app_build_version.vendor_iOs_version
    from_sms = 'METLMN'

    if [1,3].include?(Date.today.month_week) && (DateTime.now.strftime("%A").downcase == "tuesday")
      puts "Sending buyer Email............"
      buyers.each do |user|
        device = user.device
        if device
          app_platform = device.os
          app_version = device.app_version_installed
          user_company = user.company
          company_type = user_company.try(:bussiness_type)
          count_threshold = 100000000
          dynamic_vars = {"user_name" => user.name}

          if (app_platform == "android") && (app_version != android_buyer_version)
            EmailHelper.construct_conditional_email("UpdateAppNotificationEmail", "Email", "buyer", user, company_type, count_threshold, dynamic_vars)
          elsif (app_platform == "ios") && (app_version != ios_buyer_version)
            EmailHelper.construct_conditional_email("UpdateAppNotificationEmail", "Email", "buyer", user, company_type, count_threshold, dynamic_vars)
          end
        end
      end

      puts "Sending vendor Email............"
      vendors.each do |user|
        device = user.device
        if device
          app_platform = device.os
          app_version = device.app_version_installed
          user_company = user.company
          company_type = user_company.try(:bussiness_type)
          count_threshold = 100000000
          dynamic_vars = {"user_name" => user.name}

          if (app_platform == "android") && (app_version != android_vendor_version)
            EmailHelper.construct_conditional_email("UpdateAppNotificationEmail", "Email", "vendor", user, company_type, count_threshold, dynamic_vars)
          elsif (app_platform == "ios") && (app_version != ios_vendor_version)
            EmailHelper.construct_conditional_email("UpdateAppNotificationEmail", "Email", "vendor", user, company_type, count_threshold, dynamic_vars)
          end
        end
      end
    end

    if ["Wednesday"].include?(Date.today.strftime('%A'))
      puts "Sending buyer SMS............"
      buyers.each do |user|
        device = user.device
        if device
          app_platform = device.os
          app_version = device.app_version_installed
          user_company = user.company
          company_type = user_company.try(:bussiness_type)
          count_threshold = 100000000
          dynamic_vars = {"user_name" => user.name}

          if (app_platform == "android") && (app_version != android_buyer_version)
            # SmsHelper.construct_conditional_sms("UpdateAppNotificationSms", "SMS", "buyer", user, company_type, count_threshold, dynamic_vars)
          elsif (app_platform == "ios") && (app_version != ios_buyer_version)
            # SmsHelper.construct_conditional_sms("UpdateAppNotificationSms", "SMS", "buyer", user, company_type, count_threshold, dynamic_vars)
          end
        end
      end

      puts "Sending vendor SMS............"
      vendors.each do |user|
        device = user.device
        if device
          app_platform = device.os
          app_version = device.app_version_installed
          user_company = user.company
          company_type = user_company.try(:bussiness_type)
          count_threshold = 100000000
          dynamic_vars = {"user_name" => user.name}

          if (app_platform == "android") && (app_version != android_vendor_version)
            # SmsHelper.construct_conditional_sms("UpdateAppNotificationSms", "SMS", "vendor", user, company_type, count_threshold, dynamic_vars)
          elsif (app_platform == "ios") && (app_version != ios_vendor_version)
            # SmsHelper.construct_conditional_sms("UpdateAppNotificationSms", "SMS", "vendor", user, company_type, count_threshold, dynamic_vars)
          end
        end
      end
    end

  end
end

# Buyer
# https://apple.co/2YGGNpg for Iphones (ios)
# https://bit.ly/31dT8mD for Android phones.
# Vendor
# https://apple.co/2OTHM6f for Iphones (ios)
# https://bit.ly/31iaKOl for Android phones.
