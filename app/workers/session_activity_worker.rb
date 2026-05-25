class SessionActivityWorker
	include Sidekiq::Worker
	include Sidekiq::Status::Worker
	sidekiq_options queue: :session_activity, retry: true, backtrace: true

	def perform(data={})
		SessionActivityService.new(data).process
	end
end
