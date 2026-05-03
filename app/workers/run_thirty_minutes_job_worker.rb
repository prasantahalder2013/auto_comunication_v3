require 'sidekiq-scheduler'

class RunThirtyMinutesJobWorker
  include Sidekiq::Worker
  sidekiq_options queue: 'critical'

  def perform(*args)
    RunEverydayJob.every_thirty_minutes
  end
end
