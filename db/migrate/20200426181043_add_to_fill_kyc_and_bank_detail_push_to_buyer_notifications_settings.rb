class AddToFillKycAndBankDetailPushToBuyerNotificationsSettings < ActiveRecord::Migration[5.2]
  def change
    add_column :buyer_notifications_settings, :to_fill_kyc_and_bank_detail_push, :boolean, default: true
    add_column :buyer_notifications_settings, :reminder_invitation_to_download_app_sms, :boolean, default: true
    add_column :buyer_notifications_settings, :reminder_invitation_to_download_app_email, :boolean, default: true    
  end
end
