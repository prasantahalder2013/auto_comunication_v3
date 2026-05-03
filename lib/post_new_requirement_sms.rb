class PostNewRequirementSms

  def self.perform
    puts "performing PostNewRequirementEmail Email job."
    users = User.activated_buyers

    users.each do |user|
      user_company = user.company
      company_type = user_company.try(:bussiness_type)
      requirement_posted_in_last_30_days = user.buyer_requirement_activity.where(requirement_posted: true).where(BuyerRequirementActivity.arel_table[:requirement_posted_on].gt(Time.now-30.days)).size
      brought_offer_in_last_30_days = user.buyer_offer_activity.where(brought_offer: true).where(BuyerOfferActivity.arel_table[:brought_offer].gt(Time.now-30.days)).size
      dynamic_vars = {'user_name' => user.name}

      unless (requirement_posted_in_last_30_days > 0) || (brought_offer_in_last_30_days > 0)
        # if (user_company && (Date.today.month_week == 4) && (DateTime.now.strftime("%A").downcase == "thursday"))
        if (user_company && ((DateTime.now.cweek % 2) == 0) && (DateTime.now.strftime("%A").downcase == "thursday"))
          count_threshold = 10000000

          # # SmsHelper.construct_conditional_sms("PostNewRequirementSms", "SMS", "buyer", user, company_type, count_threshold)
          PushHelper.construct_conditional_push("PostNewRequirementPush", "Push", "buyer", user, company_type, count_threshold, dynamic_vars)
        end
      end
    end
  end

end
