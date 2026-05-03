class CreateSidekiqJobLogs < ActiveRecord::Migration[5.2]
  def change
    create_table :sidekiq_job_logs do |t|
      t.string  :worker_name,    null: false
      t.string  :job_id
      t.string  :status,         null: false, default: "started"  # started, completed, failed
      t.text    :error_message
      t.text    :error_backtrace
      t.text    :error_class
      t.text    :details
      t.datetime :started_at
      t.datetime :completed_at
      t.float   :duration_seconds

      t.timestamps
    end

    add_index :sidekiq_job_logs, :worker_name
    add_index :sidekiq_job_logs, :status
    add_index :sidekiq_job_logs, :started_at
  end
end
