require "test_helper"

class RequestLoggingTest < ActionDispatch::IntegrationTest
  setup do
    @log = StringIO.new
    @original_logger = Rails.logger
    Rails.logger = ActiveSupport::TaggedLogging.new(ActiveSupport::Logger.new(@log))
  end

  teardown { Rails.logger = @original_logger }

  test "the request log line has the method and path but not the client IP" do
    get "/api/v1/health/live", headers: { "REMOTE_ADDR" => "203.0.113.5" }

    assert_match %r{Started GET "/api/v1/health/live" at }, @log.string
    assert_no_match(/203\.0\.113\.5/, @log.string)
  end

  test "the swapped logger is the one in the middleware stack" do
    middlewares = Rails.application.middleware.map(&:klass)

    assert_includes middlewares, RequestLoggerWithoutIp
    assert_not_includes middlewares, Rails::Rack::Logger
  end
end
