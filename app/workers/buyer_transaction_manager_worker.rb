require 'sidekiq-scheduler'

class BuyerTransactionManagerWorker
  include Sidekiq::Worker
  include JobTrackable
  sidekiq_options queue: 'low', retry: 1

  def execute(*args)
    RunEverydayJob.tm_jobs
  end
end
