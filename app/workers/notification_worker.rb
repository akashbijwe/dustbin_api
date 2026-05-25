class NotificationWorker
	include Sidekiq::Worker
	include Sidekiq::Status::Worker
	sidekiq_options queue: :notification, retry: true, backtrace: true

	def perform(data={})
		NotificationService.new(data).set_notification
	end
end