require 'sidekiq-scheduler'

class HardWorker
  include Sidekiq::Worker

  def perform(*args)
    # Do something
    puts "sidekiq started for HardWorker"
    Rails.logger.info "sidekiq started for HardWorker"
  end
end
