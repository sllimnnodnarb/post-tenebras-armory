# Solid Queue validation loads recurring-task schema and calls abort on failure.
# A missing table or bad config must not take down the web process.
module SolidQueueSupervisorBootSafety
  def start(**options)
    super
  rescue Exception => error
    # abort() raises SystemExit, which we also swallow so Puma keeps serving.
    Rails.logger.error("[SolidQueue] Supervisor failed to start: #{error.class}: #{error.message}")
    nil
  end
end

Rails.application.config.to_prepare do
  supervisor = SolidQueue::Supervisor.singleton_class
  supervisor.prepend(SolidQueueSupervisorBootSafety) unless supervisor < SolidQueueSupervisorBootSafety
end
