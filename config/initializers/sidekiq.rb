require 'sidekiq'
require 'sidekiq-scheduler'

# Configure Sidekiq server (where jobs are processed)
Sidekiq.configure_server do |config|
  # Redis connection URL - defaults to localhost if not set
  config.redis = { url: ENV.fetch('REDIS_URL', 'redis://localhost:6379/0') }

  # Load the schedule from sidekiq.yml when Sidekiq starts
  config.on(:startup) do
    schedule_file = File.expand_path('../../sidekiq.yml', __FILE__)

    if File.exist?(schedule_file)
      yaml = YAML.load_file(schedule_file)
      Sidekiq.schedule = yaml[:schedule] || yaml
      SidekiqScheduler::Scheduler.instance.reload_schedule!
      Rails.logger.info "Sidekiq-Scheduler: Loaded #{Sidekiq.schedule.keys.count} scheduled jobs"
    else
      Rails.logger.warn "Sidekiq-Scheduler: Schedule file not found at #{schedule_file}"
    end
  end
end

# Configure Sidekiq client (where jobs are enqueued from)
Sidekiq.configure_client do |config|
  config.redis = { url: ENV.fetch('REDIS_URL', 'redis://localhost:6379/0') }
end
