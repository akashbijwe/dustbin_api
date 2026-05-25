class VersionWorker
	include Sidekiq::Worker
	include Sidekiq::Status::Worker

	sidekiq_options queue: :proposal_versions, retry: true, backtrace: true

	def perform(*args)

	end
end
