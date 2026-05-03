require 'sidekiq-scheduler'

class RunFifteenMinutesJobWorker
  include Sidekiq::Worker
  sidekiq_options queue: 'critical'

  def perform(*args)
    RunFifteenMinutesJob.perform
  end
end
