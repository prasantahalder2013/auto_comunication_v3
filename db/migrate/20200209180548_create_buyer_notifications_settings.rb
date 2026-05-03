class CreateBuyerNotificationsSettings < ActiveRecord::Migration[5.2]
  def change
    create_table :buyer_notifications_settings do |t|
      t.integer :user_id
      t.boolean :not_viewing_offers_email, default: true # Implemented
      t.boolean :not_viewing_offers_sms, default: true # Implemented
      t.boolean :not_viewing_offers_push, default: true # Implemented
      t.boolean :how_to_use_chat_email, default: true # Implemented
      t.boolean :how_to_use_chat_push, default: true # Implemented     
      t.boolean :how_to_use_info_section_email, default: true # Implemented   
      t.boolean :how_to_use_info_section_push, default: true # Implemented     
      t.boolean :invitation_to_download_app_email, default: true # Implemented     
      t.boolean :invitation_to_download_app_sms, default: true # Implemented 
      t.boolean :daily_price_notification_sms, default: true # Implemented 
      t.boolean :to_agree_to_tc_flow_email, default: true # Implemented 
      t.boolean :to_agree_to_tc_flow_sms, default: true # Implemented 
      t.boolean :to_click_on_login_start_email, default: true # Implemented 
      t.boolean :to_click_on_login_start_sms, default: true # Implemented 
      t.boolean :to_complete_registration_email, default: true # Implemented 
      t.boolean :to_complete_registration_sms, default: true # Implemented 
      t.boolean :to_fill_kyc_and_bank_detail_email, default: true # Implemented 
      t.boolean :to_fill_kyc_and_bank_detail_sms, default: true # Implemented 
      t.boolean :update_app_notification_sms, default: true # Implemented 
                  
      t.timestamps
    end
    
    buyers = User.buyers
    buyers.each do |buyer|
      BuyerNotificationsSetting.create(user_id: buyer.id)
    end
  end
end
