require 'sidekiq-scheduler'

class CourierDetailsPendingDetailsReportWorker
  include Sidekiq::Worker

  def perform(*args)
    Report::CourierDetailsPendingDetails.perform
  end
end
