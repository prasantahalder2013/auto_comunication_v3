require 'sidekiq-scheduler'

class BusinessReadyCompanyReportBuyerReportWorker
  include Sidekiq::Worker

  def perform(*args)
    Report::BusinessReadyCompanyReportBuyer.perform
  end
end
