class RunEverydayJob
  def self.generate_all_communications
    prepare_auto_communication_pref
    perform
    #tm_jobs
    vendor_tm_jobs
    webinr_jobs
    report_jobs
  end

  def self.prepare_auto_communication_pref
    begin
      bulk_populate_preferences("buyer")
      bulk_populate_preferences("vendor")
    rescue Exception => e
      AutoCommunicationError.create(
        exception_details: "Raised: #{e.inspect}",
        module: "populate_auto_communication_preferences"
      )
    end
  end

  def self.bulk_populate_preferences(user_type)
    scope_table = user_type == "buyer" ? "User.buyers" : "User.vendors"
    user_ids_sql = user_type == "buyer" ? User.buyers.select(:id).to_sql : User.vendors.select(:id).to_sql

    ActiveRecord::Base.connection.execute(<<-SQL.squish)
      INSERT INTO auto_communication_preferences (user_id, active, communication_identifier, communication_type, user_type, created_at, updated_at)
      SELECT u.id, 1, acc.communication_identifier, UPPER(acc.communication_type), acc.user_type, NOW(), NOW()
      FROM (#{user_ids_sql}) u
      CROSS JOIN auto_communication_contents acc
      WHERE acc.user_type = '#{user_type}'
        AND NOT EXISTS (
          SELECT 1 FROM auto_communication_preferences acp
          WHERE acp.user_id = u.id
            AND acp.communication_identifier = acc.communication_identifier
            AND acp.communication_type = UPPER(acc.communication_type)
            AND acp.user_type = acc.user_type
        )
    SQL
    Rails.logger.info "[prepare_auto_communication_pref] Bulk populated #{user_type} preferences"
  end

  def self.perform
    SentNotification.where("created_at < ?", Date.today - 7.days).delete_all
    UserTimezoneCommunication.where("created_at < ?", Date.today - 7.days).delete_all
    puts "Running EverydayJob -------------------------------------------------------------------------------------------------------------"
    puts "DateTime: #{Time.now}"
    puts "---------------------------------------------------------------------------------------------------------------------------------"
    begin
      InvitationToDownloadAppEmail.perform # (Migrated)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "InvitationToDownloadAppEmail")
    end

    begin
      InvitationToDownloadAppSms.perform # (Migrated)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}", module: "InvitationToDownloadAppSms")
    end

    begin
      InvitationToDownloadAppWhatsapp.perform # (Migrated)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "InvitationToDownloadAppWhatsapp")
    end

    begin
      ReminderInvitationToDownloadAppEmail.perform # (New Added)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "ReminderInvitationToDownloadAppEmail")
    end

    begin
      ReminderInvitationToDownloadAppSms.perform # (New Added)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "ReminderInvitationToDownloadAppSms")
    end

    begin
      ReminderInvitationToDownloadAppWhatsapp.perform # (New Added)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "ReminderInvitationToDownloadAppWhatsapp")
    end

    begin
      ToCompleteRegistrationEmail.perform # (Migrated)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "ToCompleteRegistrationEmail")
    end

    begin
      ToCompleteRegistrationSms.perform # (Migrated)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "ToCompleteRegistrationSms")
    end

    begin
      ToCompleteRegistrationWhatsapp.perform # (Migrated)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "ToCompleteRegistrationWhatsapp")
    end

    # begin
    #   ToCompleteRegistrationPush.perform # (Migrated)
    # rescue Exception => e
    #   AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "ToCompleteRegistrationPush")
    # end

    # begin
    #   ToAgreeToTcFlowPush.perform # (Migrated)
    # rescue Exception => e
    #   AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "ToAgreeToTcFlowPush")
    # end

    begin
      ToAgreeToTcFlowEmail.perform # (Migrated)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "ToAgreeToTcFlowEmail")
    end

    begin
      ToAgreeToTcFlowSms.perform # (Migrated)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "ToAgreeToTcFlowSms")
    end

    begin
      ToAgreeToTcFlowWhatsapp.perform # (Migrated)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "ToAgreeToTcFlowWhatsapp")
    end

    begin
      ToClickOnLoginStartEmail.perform # (Migrated)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "ToClickOnLoginStartEmail")
    end

    begin
      ToClickOnLoginStartSms.perform # (Migrated)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "ToClickOnLoginStartSms")
    end

    begin
      ToClickOnLoginStartWhatsapp.perform # (Migrated)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "ToClickOnLoginStartWhatsapp")
    end

    begin
      ToFillKycAndBankDetailEmail.perform # (Migrated)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "ToFillKycAndBankDetailEmail")
    end

    # begin
    #   ToFillKycAndBankDetailSms.perform # (Migrated)
    # rescue Exception => e
    #   AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "ToFillKycAndBankDetailSms")
    # end

    begin
      ToFillKycAndBankDetailEmail.perform # (Migrated)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "ToFillKycAndBankDetailEmail")
    end

    begin
      ToFillKycAndBankDetailPush.perform # (Migrated)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "ToFillKycAndBankDetailPush")
    end

    begin
      PostAnOfferEmail.perform # (Migrated)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "PostAnOfferEmail")
    end

    begin
      PostAnOfferSms.perform # (Migrated)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "PostAnOfferSms")
    end

    begin
      PostNewRequirementEmail.perform # (Migrated)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "PostNewRequirementEmail")
    end

    begin
      PostNewRequirementSms.perform # (Migrated)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "PostNewRequirementSms")
    end

    begin
      VendorNotViewedRequirementsNotificationEmail.perform # (New)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "VendorNotViewedRequirementsNotificationEmail")
    end

    begin
      VendorNotViewedRequirementsNotificationSms.perform # (New)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "VendorNotViewedRequirementsNotificationSms")
    end

    begin
      CustomerNotViewedOffersNotificationEmail.perform # (New)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "CustomerNotViewedOffersNotificationEmail")
    end

    begin
      CustomerNotViewedOffersNotificationSms.perform # (New)
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "CustomerNotViewedOffersNotificationSms")
    end

    begin
      UpdateAppNotificationSms.perform
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "UpdateAppNotificationSms")
    end

    begin
      TellAFriendCommunication.perform
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "TellAFriendCommunication")
    end

    puts "Finishing EverydayJob -----------------------------------------------------------------------------------------------------------"
    puts "DateTime: #{Time.now}"
    puts "---------------------------------------------------------------------------------------------------------------------------------"
  end

  def self.tm_jobs
    begin
      Tm::GenerateSalesContract.perform
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "Tm::GenerateSalesContract")
    end

    begin
      Tm::UploadSignedSalesContract.perform
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "Tm::UploadSignedSalesContract")
    end

    begin
      Tm::AdvancePaymentDetail.perform
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "Tm::AdvancePaymentDetail")
    end

    begin
      Tm::DraftBl.perform
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "Tm::DraftBl")
    end

    begin
      Tm::CopyDocument.perform
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "Tm::CopyDocument")
    end

    begin
      Tm::CutoffDateUnavailable.perform
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "Tm::CutoffDateUnavailable")
    end

    begin
      Tm::CutoffDateAvailable.perform
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "Tm::CutoffDateAvailable")
    end

    begin
      Tm::EtaAvailable.perform
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "Tm::EtaAvailable")
    end

    begin
      Tm::FinalPaymentAndEtaCondition.perform
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "Tm::FinalPaymentAndEtaCondition")
    end

    begin
      Tm::BirdsEyeView.perform
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "Tm::BirdsEyeView")
    end
  end

  def self.vendor_tm_jobs
    begin
      TmVendor::AdvancePaids.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::AdvancePaids.populate")
    end

    begin
      TmVendor::CourierDetails.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::CourierDetails.populate")
    end

    begin
      TmVendor::FinalPaymentPaid.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::FinalPaymentPaid.populate")
    end

    begin
      TmVendor::GeneratePurchaseContract.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::GeneratePurchaseContract.populate")
    end

    begin
      TmVendor::ReleaseOfContainers.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::ReleaseOfContainers.populate")
    end

    begin
      TmVendor::UpdateCopyDocs.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::UpdateCopyDocs.populate")
    end

    begin
      TmVendor::UpdateDraftBL.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::UpdateDraftBL.populate")
    end

    begin
      TmVendor::UpdateInvoiceList.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::UpdateInvoiceList.populate")
    end

    begin
      TmVendor::UpdateLoadingDetailsLoadphotos.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::UpdateLoadingDetailsLoadphotos.populate")
    end

    begin
      TmVendor::UpdateLoadingDetailsLoadplanning.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::UpdateLoadingDetailsLoadplanning.populate")
    end

    begin
      TmVendor::UpdateLoadingDetailsWeighmentphotos.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::UpdateLoadingDetailsWeighmentphotos.populate")
    end

    begin
      TmVendor::UpdateOriginalDoc.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::UpdateOriginalDoc.populate")
    end

    begin
      TmVendor::UpdateShipmentSchedule.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::UpdateShipmentSchedule.populate")
    end

    begin
      TmVendor::UploadPerformaInvoice.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::UploadPerformaInvoice.populate")
    end

    begin
      TmVendor::UploadSalesContract.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::UploadSalesContract.populate")
    end

    begin
      TmVendor::UploadSignedContract.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::UploadSignedContract.populate")
    end

    begin
      TmVendor::BirdsEyeView.perform
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "TmVendor::BirdsEyeView")
    end

    # WhatsApp jobs from /lib/tm_vendor
    begin
      TmVendor::UpdateDraftBLWhatsapp.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::UpdateDraftBLWhatsapp.populate")
    end
    begin
      TmVendor::UploadSignedPurchaseContractFobWhatsapp.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::UploadSignedPurchaseContractFobWhatsapp.populate")
    end
    begin
      TmVendor::FinalPaymentAcknowledgementPendingWhatsapp.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::FinalPaymentAcknowledgementPendingWhatsapp.populate")
    end
    begin
      TmVendor::DraftBLRejectedWhatsapp.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::DraftBLRejectedWhatsapp.populate")
    end
    begin
      TmVendor::CourierDetailsWhatsapp.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::CourierDetailsWhatsapp.populate")
    end
    begin
      TmVendor::UpdateShipmentDetailsWhatsapp.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::UpdateShipmentDetailsWhatsapp.populate")
    end
    begin
      TmVendor::UpdateLoadByDatePlanningWhatsapp.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::UpdateLoadByDatePlanningWhatsapp.populate")
    end
    begin
      TmVendor::FinalPaymentAcknowledgementPendingFobWhatsapp.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::FinalPaymentAcknowledgementPendingFobWhatsapp.populate")
    end
    begin
      TmVendor::UploadSignedPurchaseContractWhatsapp.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::UploadSignedPurchaseContractWhatsapp.populate")
    end
    begin
      TmVendor::UpdateLoadingDetailsWhatsapp.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::UpdateLoadingDetailsWhatsapp.populate")
    end
    begin
      TmVendor::UpdateLoadingDetailsFobWhatsapp.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::UpdateLoadingDetailsFobWhatsapp.populate")
    end
    begin
      TmVendor::ShipperDetailsWhatsapp.populate
    rescue Exception => e
      AutoCommunicationError.create(exception_details: "Raised: #{e.inspect}", module: "TmVendor::ShipperDetailsWhatsapp.populate")
    end
  end

  def self.webinr_jobs
    # begin
    #   IntroWebinarComunication.perform
    # rescue Exception => e
    #   AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "IntroWebinarComunication")
    # end

    # begin
    #   FeatureWebinarComunication.perform
    # rescue Exception => e
    #   AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "FeatureWebinarComunication")
    # end

    # begin
    #   TransactionWebinarComunication.perform
    # rescue Exception => e
    #   AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "TransactionWebinarComunication")
    # end

  end

  def self.report_jobs
    begin
      Report::AdvancePaymentDetail.perform
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "Report::AdvancePaymentDetail")
    end

    begin
      Report::EtaFinalPaymentDetail.perform
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "Report::EtaFinalPaymentDetail")
    end

    begin
      Report::CourierDetailsPendingDetails.perform
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "Report::CourierDetailsPendingDetails")
    end

    begin
      Report::FinalInvoicePaymentPendingDetail.perform
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "Report::FinalInvoicePaymentPendingDetail")
    end

    begin
      Report::FinalInvoicePaymentApprovalPendingDetail.perform
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "Report::FinalInvoicePaymentApprovalPendingDetail")
    end

    begin
      Report::BusinessReadyCompanyReportBuyer.perform
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "Report::BusinessReadyCompanyReportBuyer")
    end

    begin
      a = AnalyticsBuyerReport::ExclusiveOfferLastWeek.new
      a.populate
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "AnalyticsBuyerReport::ExclusiveOfferLastWeek")
    end

    begin
      a = AnalyticsVendorReport::ExclusiveOfferLastWeek.new
      a.populate
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "AnalyticsVendorReport::ExclusiveOfferLastWeek")
    end
  end

  def self.every_thirty_minutes
    begin
      Report::EtaFinalPaymentDetail.perform
    rescue Exception => e
      AutoCommunicationError.create( exception_details: "Raised: #{e.inspect}",  module: "Report::EtaFinalPaymentDetail")
    end
  end
end



# VendorToVisitAppEmail.perform
# UpdateAppNotificationSms.perform (Suspended temporary 2nd May 2020)

# HowToUseChatForBuyerEmail.perform
# HowToUseChatForVendorEmail.perform
# HowToUseChatForBuyerPush.perform
# HowToUseChatForVendorPush.perform
#
# InfoSectionForBuyerEmail.perform
# InfoSectionForVendorEmail.perform
# InfoSectionForBuyerPush.perform
# InfoSectionForVendorPush.perform

# BuyerNotViewedOffersNotificationSms.perform # (Depricated)
# BuyerNotViewedOffersNotificationEmail.perform # (Depricated)
# BuyerNotViewedOffersNotificationPush.perform # (Depricated)
# VendorNotViewedOffersNotificationSms.perform # (Depricated)
# VendorNotViewedOffersNotificationEmail.perform # (Depricated)
# VendorNotViewedOffersNotificationPush.perform # (Depricated)
# VendorDraftOffersNotificationEmail.perform
