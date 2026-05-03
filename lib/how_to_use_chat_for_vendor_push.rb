class HowToUseChatForVendorPush
  def self.perform
    if Date.today.day == 7
      users = User.vendors

      users.each do |user|
        notifications_setting = user.notifications_setting
        if notifications_setting.try(:how_to_use_chat_push)
          phone_sms = (Rails.env == "development") ? '919836157098' : (user.phone.gsub(/[^0-9]/, '') if user.phone)
          msg_sms = "Dear #{user.name}, Using Chat option, you can always reach out to Customers and ask more details about requirements, negotitate prices and post an offer to finalise business across the globle in a single click."
          send_push_now(msg_sms)
        end
      end
    end
  end
end
