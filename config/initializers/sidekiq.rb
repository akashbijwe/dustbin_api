require 'sidekiq'
require 'sidekiq/web'
require 'sidekiq-status'
#require 'sidekiq/testing/inline'

Sidekiq::Web.use(Rack::Auth::Basic) do |user, password|
	[user, password] == ["admin", "admin123!"]
end
Sidekiq.configure_server do |config|
	config.redis = {url: ENV['REDIS_URL'], :size => 22}
	Sidekiq::Status.configure_server_middleware config
end

Sidekiq.configure_client do |config|
	config.redis = {url: ENV['REDIS_URL'], :size => 1}
	Sidekiq::Status.configure_client_middleware config
end
Sidekiq::Extensions.enable_delay!

#Sidekiq.hook_rails!
#Sidekiq.remove_delay!

