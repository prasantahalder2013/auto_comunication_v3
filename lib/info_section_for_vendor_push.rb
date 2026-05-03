class InfoSectionForVendorPush
  def self.perform
    if Date.today.day == 2
      users = User.vendors

      users.each do |user|
        notifications_setting = user.notifications_setting
        if notifications_setting.try(:how_to_use_info_section_push)
          phone_sms = (Rails.env == "development") ? '919836157098' : (user.phone.gsub(/[^0-9]/, '') if user.phone)
          msg_sms = "Dear #{user.name}, You can learn Salient Featuers of App, can know How to Use the same explained in illustrative videos and know much more about Metal Market around the World - all at one place and a single click away - Info Section on the App."
          send_push_now(msg_sms)
        end
      end
    end
  end
end
