class PlanSubscriptionWorker
	include Sidekiq::Worker
	include Sidekiq::Status::Worker
	sidekiq_options queue: :order, retry: true, backtrace: true

	def perform(data={})
		PlanSubscriptionService.new(data).activate_beginner_plan
	end
end