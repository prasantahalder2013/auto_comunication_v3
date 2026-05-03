require 'sidekiq-scheduler'

class PopulateAutoPriceDataVendorReportWorker
  include Sidekiq::Worker
  include JobTrackable
  sidekiq_options queue: 'low', retry: 1

  def execute(*args)
    PopulateAutoPriceDataVendor.prepare_data
  end
end
