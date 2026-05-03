require 'sidekiq-scheduler'

class OfficeEverydayReportPrepareWorker
  include Sidekiq::Worker

  def perform(*args)
    OfficeEverydayReportPrepare.new.send_out_sms_report
  end
end
