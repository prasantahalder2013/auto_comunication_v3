module JobTrackable
  extend ActiveSupport::Concern

  included do
    # Override perform to wrap with logging
    # Workers including this concern should define `execute` instead of `perform`
  end

  def perform(*args)
    job_log = SidekiqJobLog.create!(
      worker_name: self.class.name,
      job_id: self.jid,
      status: "started",
      started_at: Time.current
    )

    Rails.logger.info "[JOB TRACKER] #{self.class.name} started (job_id: #{self.jid})"

    execute(*args)

    duration = Time.current - job_log.started_at
    job_log.update!(
      status: "completed",
      completed_at: Time.current,
      duration_seconds: duration.round(2)
    )

    Rails.logger.info "[JOB TRACKER] #{self.class.name} completed in #{duration.round(2)}s"
  rescue => e
    duration = job_log.started_at ? (Time.current - job_log.started_at).round(2) : nil

    job_log.update!(
      status: "failed",
      completed_at: Time.current,
      duration_seconds: duration,
      error_class: e.class.name,
      error_message: e.message,
      error_backtrace: e.backtrace&.first(50)&.join("\n"),
      details: build_error_details(e, args)
    )

    Rails.logger.error "[JOB TRACKER] #{self.class.name} FAILED after #{duration}s — #{e.class}: #{e.message}"

    raise # Re-raise so Sidekiq retry mechanism kicks in
  end

  private

  def build_error_details(error, args)
    {
      arguments: args,
      ruby_version: RUBY_VERSION,
      rails_env: Rails.env,
      hostname: Socket.gethostname,
      pid: Process.pid,
      thread_id: Thread.current.object_id
    }.to_json
  rescue
    nil
  end
end
