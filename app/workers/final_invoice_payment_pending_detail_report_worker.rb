require 'sidekiq-scheduler'

class FinalInvoicePaymentPendingDetailReportWorker
  include Sidekiq::Worker

  def perform(*args)
    Report::FinalInvoicePaymentPendingDetail.perform
  end
end
