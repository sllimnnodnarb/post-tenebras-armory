require "test_helper"

class SolidQueueSchemaTest < ActiveSupport::TestCase
  test "solid queue tables live in the primary database" do
    assert ActiveRecord::Base.connection.data_source_exists?("solid_queue_jobs")
    assert ActiveRecord::Base.connection.data_source_exists?("solid_queue_ready_executions")
  end
end
