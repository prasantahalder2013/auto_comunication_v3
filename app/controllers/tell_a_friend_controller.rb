class TellAFriendController < ApplicationController
  # POST   /tell_a_friend(.:format)
  def create
    user_type = params[:user_type]

    if user_type == "buyer"
      tell_a_friend = TellAfriend.find_by(seq_id: params[:tell_a_friend_id], is_onboarded: false)
      count_threshold = 10000000
      user = User.find_by(email: tell_a_friend.customer_email, rating: "positive")
      referrer = User.find(tell_a_friend.introducer_id)
      referrer_company = Company.find(tell_a_friend.introducer_company_id)
      company_type = referrer_company.try(:bussiness_type)
      referrer_name = referrer.name
      referrer_company_name = referrer_company.name
      payload = {"name" => tell_a_friend.customer_name, "referrer_name" => referrer_name, "referrer_company" => referrer_company_name}

      unless user      
        EmailHelper.construct_conditional_email_and_deliver_now("TellAFriendEmail", "Email", "buyer", tell_a_friend.customer_email, tell_a_friend.customer_name, "import", count_threshold, payload) 

        SmsHelper.construct_conditional_sms_and_deliver_now("TellAFriendSms", "SMS", "buyer", tell_a_friend.customer_mobile_no, tell_a_friend.customer_name, "import", count_threshold, payload)   
      end      
    elsif user_type == "vendor"
      tell_a_friend = TellAfriendVendor.find_by(seq_id: params[:tell_a_friend_id], is_onboarded: false)
      count_threshold = 10000000
      user = User.find_by(email: tell_a_friend.customer_email, rating: "positive")
      referrer = User.find(tell_a_friend.introducer_id)
      referrer_company = Company.find(tell_a_friend.introducer_company_id)
      company_type = referrer_company.try(:bussiness_type)
      referrer_name = referrer.name
      referrer_company_name = referrer_company.name
      payload = {"name" => tell_a_friend.customer_name, "referrer_name" => referrer_name, "referrer_company" => referrer_company_name}

      unless user      
        EmailHelper.construct_conditional_email_and_deliver_now("TellAFriendEmail", "Email", "vendor", tell_a_friend.customer_email, tell_a_friend.customer_name, "export", count_threshold, payload) 

        
        SmsHelper.construct_conditional_sms_and_deliver_now("TellAFriendSms", "SMS", "vendor", tell_a_friend.customer_mobile_no, tell_a_friend.customer_name, "export", count_threshold, payload)   
      end 
    end    
  end
end
