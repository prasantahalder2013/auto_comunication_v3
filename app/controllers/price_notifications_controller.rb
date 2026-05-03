class PriceNotificationsController < ApplicationController
  # GET  /price_notifications(.:format)
  def index
    if params[:user_type] == "vendor"
      @price_notifications = PriceNotification.where(notification_type: "VENDOR_REQUIREMENTS_AVAILABLE")
    elsif params[:user_type] == "customer"
      @price_notifications = PriceNotification.where(notification_type: "BUYER_OFFERS_AVAILABLE")
    end    
    
    render json: @price_notifications
  end
  
  # POST /price_notifications(.:format)
  def create
    if params[:user_type] == "vendor"
      # user = User.find(params[:user_ids])
      # @price_notification = user.price_notification
      Thread.new do
        PopulateAutoPriceDataVendor.prepare_data(params[:user_ids])
      end
    elsif params[:user_type] == "customer"
      Thread.new do
        PopulateAutoPriceData.prepare_data(params[:user_ids])
      end      
    end
    
    render json: {message: "Generating data in the background, please check after few minutes."}
  end
end
