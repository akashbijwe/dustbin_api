require_relative 'boot'

require 'rails/all'

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module DustbinApi2
	class Application < Rails::Application
		# Initialize configuration defaults for originally generated Rails version.
		config.load_defaults 5.1

		# Run "rake -D time" for a list of tasks for finding time zone names. Default is UTC.
		config.time_zone = 'Mumbai'
		config.active_record.default_timezone = :local

		# Settings in config/environments/* take precedence over those specified here.
		# Application configuration should go into files in config/initializers
		# -- all .rb files in that directory are automatically loaded.
		config.autoload_paths += %W( #{config.root}/lib #{config.root}/lib/core_ext/)
		config.autoload_paths += Dir[Rails.root.join('app', 'api', '*')]

		config.active_job.queue_adapter = :sidekiq
	end
end
