class HowToUseChatForBuyerPush
  def self.perform
    if Date.today.day == 2
      users = User.vendors

      users.each do |user|
        notifications_setting = user.notifications_setting
        if notifications_setting.try(:how_to_use_chat_push)
          phone_sms = (Rails.env == "development") ? '919836157098' : (user.phone.gsub(/[^0-9]/, '') if user.phone)
          msg_sms = "Dear #{user.name}, Using Chat option, you can always reach out to yards and ask more details about offer, negotitate prices and finalise business across the globle in a single click."
          send_push_now(msg_sms)
        end
      end
    end
  end
end
