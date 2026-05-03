require 'sidekiq-scheduler'

class EtaFinalPaymentDetailReportWorker
  include Sidekiq::Worker

  def perform(*args)
    Report::EtaFinalPaymentDetail.perform
  end
end
