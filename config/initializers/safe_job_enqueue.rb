# Active Storage enqueues AnalyzeJob/PurgeJob during a successful save.
# A queue outage should not turn that save into a 500.
module SafeActiveJobEnqueue
  def enqueue(options = {})
    super
  rescue StandardError => error
    Rails.logger.error("[ActiveJob] Failed to enqueue #{self.class.name}: #{error.class}: #{error.message}")
    self
  end
end

Rails.application.config.to_prepare do
  ActiveJob::Base.prepend(SafeActiveJobEnqueue) unless ActiveJob::Base < SafeActiveJobEnqueue
end
