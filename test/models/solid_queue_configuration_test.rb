require "test_helper"

class SolidQueueConfigurationTest < ActiveSupport::TestCase
  test "production recurring schedule does not start a scheduler" do
    configuration = SolidQueue::Configuration.new(mode: :async, standalone: false)

    assert configuration.valid?, configuration.errors.full_messages.join(", ")
    assert_empty configuration.send(:recurring_tasks)
    assert_empty configuration.send(:schedulers)
  end
end
