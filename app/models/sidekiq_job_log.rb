class SidekiqJobLog < ApplicationRecord
  validates :worker_name, presence: true
  validates :status, presence: true, inclusion: { in: %w[started completed failed] }

  scope :failed, -> { where(status: "failed") }
  scope :completed, -> { where(status: "completed") }
  scope :recent, -> { order(created_at: :desc) }
  scope :today, -> { where("started_at >= ?", Time.zone.beginning_of_day) }
  scope :for_worker, ->(name) { where(worker_name: name) }

  # Quick check: did this worker succeed today?
  def self.succeeded_today?(worker_name)
    for_worker(worker_name).today.completed.exists?
  end

  # Quick check: did this worker fail today?
  def self.failed_today?(worker_name)
    for_worker(worker_name).today.failed.exists?
  end
end
