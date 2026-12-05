# Don't write the client's IP address into the request log.
#
# Rails logs every request as
#   Started GET "/api/v2/instances/example.social" for 203.0.113.5 at ...
# which ties the visitor's IP to the server they are about to post to. This app
# has no use for the IP (it never looks at who is asking), so leave it out:
#   Started GET "/api/v2/instances/example.social" at ...
#
# started_request_message is the documented hook for this line; everything else
# (log tags, instrumentation, Rails::Rack::SilenceRequest in front of it) is
# unchanged. Swapping here, after config/environments/*, keeps the log_tags set
# there.
class RequestLoggerWithoutIp < Rails::Rack::Logger
  private
    def started_request_message(request)
      sprintf('Started %s "%s" at %s',
        request.raw_request_method,
        request.filtered_path,
        Time.now)
    end
end

Rails.application.config.middleware.swap Rails::Rack::Logger, RequestLoggerWithoutIp,
  Rails.application.config.log_tags
