require 'sidekiq-scheduler'

class PopulateAutoPriceDataReportWorker
  include Sidekiq::Worker
  include JobTrackable
  sidekiq_options queue: 'low', retry: 1

  def execute(*args)
    PopulateAutoPriceData.prepare_data
  end
end
