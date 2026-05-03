class CreateVendorNotificationsSettings < ActiveRecord::Migration[5.2]
  def change
    create_table :vendor_notifications_settings do |t|
      t.integer :user_id
      t.boolean :how_to_use_chat_email, default: true # Implemented
      t.boolean :how_to_use_chat_push, default: true # Implemented      
      t.boolean :how_to_use_info_section_email, default: true # Implemented 
      t.boolean :how_to_use_info_section_push, default: true # Implemented       
      t.boolean :invitation_to_download_app_email, default: true # Implemented     
      t.boolean :invitation_to_download_app_sms, default: true # Implemented 
      t.boolean :post_an_offer_email, default: true # Implemented 
      t.boolean :post_an_offer_sms, default: true # Implemented 
      t.boolean :daily_price_notification_sms, default: true # Implemented 
      t.boolean :to_agree_to_tc_flow_email, default: true # Implemented 
      t.boolean :to_agree_to_tc_flow_sms, default: true # Implemented 
      t.boolean :to_complete_registration_email, default: true # Implemented 
      t.boolean :to_complete_registration_sms, default: true # Implemented 
      t.boolean :to_fill_kyc_and_bank_detail_email, default: true # Implemented 
      t.boolean :to_fill_kyc_and_bank_detail_sms, default: true # Implemented 
      t.boolean :update_app_notification_sms, default: true # Implemented 
      t.boolean :not_viewed_offers_notification_email, default: true # Implemented 
      t.boolean :not_viewed_offers_notification_sms, default: true # Implemented 
      t.boolean :not_viewed_offers_notification_push, default: true # Implemented 
      t.boolean :to_visit_app_email, default: true # Implemented 
      t.boolean :to_visit_app_sms, default: true # Implemented 
      
      t.timestamps
    end
    
    vendors = User.vendors
    vendors.each do |vendor|
      VendorNotificationsSetting.create(user_id: vendor.id)
    end
  end
end
