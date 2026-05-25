Rails.application.configure do

  # Settings specified here will take precedence over those in config/application.rb.

  # In the development environment your application's code is reloaded on
  # every request. This slows down response time but is perfect for development
  # since you don't have to restart the web server when you make code changes.
  config.cache_classes = true

  # Do not eager load code on boot.
  config.eager_load = true

  # Show full error reports.
  config.consider_all_requests_local = true

  # Enable/disable caching. By default caching is disabled.
  if Rails.root.join('tmp/caching-dev.txt').exist?
    #config.action_controller.perform_caching = true

    #config.cache_store = :memory_store
    #config.public_file_server.headers = {
    #'Cache-Control' => "public, max-age=#{2.days.seconds.to_i}"
    #}
  else
    #config.action_controller.perform_caching = false

    #config.cache_store = :null_store
  end

  #config.cache_store = :dalli_store, nil, { :namespace => 'dustbin_api', :expires_in => 1.day, :compress => true }
  config.cache_store = :mem_cache_store, (ENV["MEMCACHIER_SERVERS"] || "").split(","), {:username => ENV["MEMCACHIER_USERNAME"], :password => ENV["MEMCACHIER_PASSWORD"],:failover => true, :socket_timeout => 1.5, :socket_failure_delay => 0.2, :down_retry_delay => 60 }
  # Don't care if the mailer can't send.
  #config.action_mailer.raise_delivery_errors = true

  config.action_mailer.perform_caching = true

  # Print deprecation notices to the Rails logger.
  config.active_support.deprecation = :notify

  # Raise an error on page load if there are pending migrations.
  config.active_record.migration_error = :page_load

  # Debug mode disables concatenation and preprocessing of assets.
  # This option may cause significant delays in view rendering with a large
  # number of complex assets.
  config.assets.debug = true #no prd
  config.assets.compile = true

  # Suppress logger output for asset requests.
  config.assets.quiet = true #no prd

  # Raises error for missing translations
  config.action_view.raise_on_missing_translations = true #no prd

#============================================================================================

  config.log_level = :debug

  # Prepend all log lines with the following tags.
  config.log_tags = [ :request_id ]

  config.i18n.fallbacks = true

  # Use default logging formatter so that PID and timestamp are not suppressed.
  config.log_formatter = ::Logger::Formatter.new

  # Use a different logger for distributed setups.
  # require 'syslog/logger'
  # config.logger = ActiveSupport::TaggedLogging.new(Syslog::Logger.new 'app-name')

  if ENV["RAILS_LOG_TO_STDOUT"].present?
    logger           = ActiveSupport::Logger.new(STDOUT)
    logger.formatter = config.log_formatter
    config.logger    = ActiveSupport::TaggedLogging.new(logger)
  end

  # Do not dump schema after migrations.
  config.active_record.dump_schema_after_migration = false

  
  config.action_mailer.raise_delivery_errors = true
  config.action_mailer.perform_deliveries = true
  config.action_mailer.default_url_options = { host: ENV['dustbin_work_host']}
  config.action_mailer.delivery_method = :smtp
  config.action_mailer.smtp_settings = {
    address: 'smtp.gmail.com',
    port: 587,
    domain: 'example.com',
    user_name: ENV['sms_username'],
    password: ENV['sms_password'],
    authentication: 'plain',
    enable_starttls_auto: true    
  }
end
