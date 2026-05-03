class SendPushController < ApplicationController
  # POST /send_push(.:format)
  def create
    @users = User.find(params[:user_ids])
    msg_sms = params[:message]
    
    Rails.logger.info "======================================@users size: #{@users.size}"
    
    Thread.new do
      @users.each do |user|
        Rails.logger.info "======================================user: #{user.attributes}"
        user.send_push_now(msg_sms)
      end
    end  
    
    render json: {message: "Sending push in the background, please check after few minutes."}  
  end  
end
