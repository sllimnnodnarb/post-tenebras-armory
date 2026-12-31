require "active_support/core_ext/integer/time"

Rails.application.configure do
  # Settings specified here will take precedence over those in config/application.rb.

  # Code is not reloaded between requests.
  config.enable_reloading = false

  # Eager load code on boot for better performance and memory savings (ignored by Rake tasks).
  config.eager_load = true

  # Full error reports are disabled.
  config.consider_all_requests_local = false

  # Turn on fragment caching in view templates.
  config.action_controller.perform_caching = true

  # Cache assets for far-future expiry since they are all digest stamped.
  config.public_file_server.headers = { "cache-control" => "public, max-age=#{1.year.to_i}" }

  # Enable serving of images, stylesheets, and JavaScripts from an asset server.
  # config.asset_host = "http://assets.example.com"

  # Heroku's filesystem is ephemeral; keep listing photos in S3.
  config.active_storage.service = :amazon

  # Assume all access to the app is happening through a SSL-terminating reverse proxy.
  config.assume_ssl = true

  # Force all access to the app over SSL, use Strict-Transport-Security, and use secure cookies.
  config.force_ssl = true

  # Skip http-to-https redirect for the default health check endpoint.
  # config.ssl_options = { redirect: { exclude: ->(request) { request.path == "/up" } } }

  # Log to STDOUT with the current request id as a default log tag.
  config.log_tags = [ :request_id ]
  config.logger   = ActiveSupport::TaggedLogging.logger(STDOUT)

  # Change to "debug" to log everything (including potentially personally-identifiable information!)
  config.log_level = ENV.fetch("RAILS_LOG_LEVEL", "info")

  # Prevent health checks from clogging up the logs.
  config.silence_healthcheck_path = "/up"

  # Don't log any deprecations.
  config.active_support.report_deprecations = false

  # Single Heroku dyno: keep cache in process memory instead of a missing cache DB.
  config.cache_store = :memory_store

  # Keep Solid Queue, but store its tables in the primary DATABASE_URL database.
  config.active_job.queue_adapter = :solid_queue

  # Ignore bad email addresses and do not raise email delivery errors.
  # Missing SMTP credentials skip delivery so inquiry saves still succeed.
  config.action_mailer.raise_delivery_errors = false

  # Set host to be used by links generated in mailer templates.
  config.action_mailer.default_url_options = {
    host: ENV["CANONICAL_HOST"].presence || "posttenebrasarmory.com",
    protocol: "https"
  }

  smtp_ready = ENV["SMTP_USERNAME"].present? && ENV["SMTP_PASSWORD"].present?
  config.action_mailer.delivery_method = :smtp
  config.action_mailer.perform_deliveries = smtp_ready
  config.action_mailer.smtp_settings = {
    address: "mail.privateemail.com",
    port: 465,
    ssl: true,
    tls: true,
    user_name: ENV["SMTP_USERNAME"],
    password: ENV["SMTP_PASSWORD"],
    authentication: :plain,
    enable_starttls_auto: false
  }

  # Enable locale fallbacks for I18n (makes lookups for any locale fall back to
  # the I18n.default_locale when a translation cannot be found).
  config.i18n.fallbacks = true

  # Do not dump schema after migrations.
  config.active_record.dump_schema_after_migration = false

  # Only use :id for inspections in production.
  config.active_record.attributes_for_inspect = [ :id ]

  # Allow the canonical domain, the www alias, and the Heroku hostname.
  config.hosts = [
    "posttenebrasarmory.com",
    "www.posttenebrasarmory.com",
    "post-tenebras-armory-1fe7f0492c1e.herokuapp.com"
  ]

  # Skip DNS rebinding protection for health checks and ACM validation.
  config.host_authorization = {
    exclude: ->(request) { request.path == "/up" || request.path.start_with?("/.well-known/") }
  }

  require Rails.root.join("lib/canonical_host_redirect")
  config.middleware.insert_before 0, CanonicalHostRedirect
end
