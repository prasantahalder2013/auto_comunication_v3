class CutoffDateChangeNotificationsController < ApplicationController
  # POST /cutoff_date_change_notifications(.:format)
  def create
    Thread.new do
      user_id = params[:user_id]
      qty = params[:qty]
      product = params[:product]
      purchase_date = params[:purchase_date]
      sales_contract_number = params[:sales_contract_number]
      container_number = params[:container_number]
      cutoff_date = params[:cutoff_date]
    
      Tm::CutoffDateChange.changed(user_id, qty, product, purchase_date, sales_contract_number, container_number, cutoff_date)
    end
    
    render json: {message: "Processing data in the background."}
  end
end
