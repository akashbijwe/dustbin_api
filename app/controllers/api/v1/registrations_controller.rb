class Api::V1::RegistrationsController < Devise::RegistrationsController

	#skip_before_action :doorkeeper_authorize!
	respond_to :json

	def new
		super
	end

	def create
		super do |resource|
			log_session_activity('registration', resource)
			PlanSubscriptionWorker.perform_async({type: 'signup', current_user_id: resource.id})
			#Notify-admin-that-new-user-signup-with-details
			MailerWorker.perform_async({type: 'new_signup_notify_admin', current_user_id: resource.id})
		end
	end

	def edit
	end

	def update
	end
end
