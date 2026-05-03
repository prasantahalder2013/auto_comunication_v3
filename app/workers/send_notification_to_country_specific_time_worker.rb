require 'sidekiq-scheduler'

class SendNotificationToCountrySpecificTimeWorker
  include Sidekiq::Worker
  sidekiq_options queue: 'critical'

  def perform(*args)
    SendNotificationToCountrySpecificTime.deliver_sms
  end
end
