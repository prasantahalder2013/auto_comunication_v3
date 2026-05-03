class WelcomeWhatsapp
  def self.perform
    puts "performing Welcome Whatsapp job."
    @start_of_today = Date.today.beginning_of_day.strftime("%s")
    @end_of_today = Date.today.end_of_day.strftime("%s")

    buyer_visited_today = UserAnalytic.distinct(:user_id).where(access_time: (@start_of_today..@end_of_today))
    buyer_visited_today_id = ((buyer_visited_today.map { |b| b.user_id }).uniq).reject { |c| c == 0 }
    users = []
    buyer_visited_today_id.each do |u_id|
      user = User.find(u_id)
      unless user.user_analytics.where.not(access_time: (@start_of_today..@end_of_today)).length > 0
        users << user
      end
    end

    users.each do |user|
      notifications_setting = user.notifications_setting
      user_company = user.company
      company_type = user_company.try(:bussiness_type)
      count_threshold = 0
      dynamic_vars = [{ "type": "text", "text": user.name }]
      button_1 = nil
      button_2 = nil

      if company_type == "import" # for buyer
        WhatsappHelper.construct_conditional_whatsapp("WelcomeWhatsapp", "Whatsapp", "buyer", user, company_type, count_threshold, dynamic_vars, button_1, button_2)
      elsif company_type == "export" # for vendor
        # WhatsappHelper.construct_conditional_whatsapp("WelcomeWhatsapp", "Whatsapp", "vendor", user, company_type, count_threshold, dynamic_vars, button_1, button_2)
      end
    end
  end
end
