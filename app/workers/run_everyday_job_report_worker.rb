require 'sidekiq-scheduler'

class RunEverydayJobReportWorker
  include Sidekiq::Worker
  include JobTrackable
  sidekiq_options queue: 'low', retry: 1

  def execute(*args)
    RunEverydayJob.generate_all_communications
  end
end
