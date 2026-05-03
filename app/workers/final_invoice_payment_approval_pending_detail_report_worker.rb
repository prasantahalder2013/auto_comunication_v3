require 'sidekiq-scheduler'

class FinalInvoicePaymentApprovalPendingDetailReportWorker
  include Sidekiq::Worker

  def perform(*args)
    Report::FinalInvoicePaymentApprovalPendingDetail.perform
  end
end
