require 'sidekiq-scheduler'

class MarketingInchargeReportWorker
  include Sidekiq::Worker

  def perform(*args)
    MarketingInchargeReport.populate
  end
end
