require 'sidekiq-scheduler'

class AdvancePaymentDetailReportWorker
  include Sidekiq::Worker

  def perform(*args)
    Report::AdvancePaymentDetail.perform
  end
end
