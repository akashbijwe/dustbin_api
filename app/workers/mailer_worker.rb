class MailerWorker
	include Sidekiq::Worker
	include Sidekiq::Status::Worker
	sidekiq_options queue: :mailer, retry: true, backtrace: true

	def perform(data={})
		if data['type'].to_s == 'send_proposal' #negotiation from user side
			EmailRequestService.new(data, 'Proposal').process
		elsif data['type'].to_s == 'reset_password'
			user = User.find_by_id(data['user_id'])
			token = data['token']
			UserMailer.reset_password(user, token).deliver!
		elsif data['type'].to_s == 'send_negotiation' #negotiation from Client side
			current_user = User.find_by_slug(data['email']['user_id'])
			client = current_user.clients.find_by_id(data['client_id'])
			proposal = client.proposals.find_by_id(data['proposal_id'])
			subject = 'Test'
			body = 'Test'
			proposal.update(status: Proposal.statuses['sent'], authorized_emails: [current_user.email], sender_id: data['sender_id'])
			UserMailer.send_client_proposal(current_user, client, proposal, current_user.email, subject, body).deliver!
		elsif data['type'] == "resend_confirmation"
			user = User.find_by_id(data['user_id'])
			UserMailer.resend_confirmation_mail(user, data['token']).deliver!
		elsif data['type'] == "send_contract"
			EmailRequestService.new(data, 'Contract').process
		elsif data['type'] == "change_password_notification"
			user = User.find_by_id(data['user_id'])
			UserMailer.change_password_notification(user, data['token']).deliver!
		elsif data["type"] == "notify_admin_query"
			query = Query.find_by_id(data['query_id'])
			if query.present?
				UserMailer.notify_query_to_admin(query).deliver!
				UserMailer.notify_query_report_to_guest(query).deliver!
			end
		elsif data['type'] == "reply_guest"
			query = Query.find_by_id(data['query_id'])
			UserMailer.reply_query_report_to_guest(query).deliver! if query.present?
		elsif data['type'] == "accept_contract"
			contract = Contract.find_by_id(data['contract_id'])
			contract_user = contract.user
			current_user = User.find_by_id(data['current_user'])
			
			NotificationMailer.send_accept_contract_notification(contract_user, current_user, contract).deliver!
		elsif data['type'] == "reject_contract"
			contract = Contract.find_by_id(data['contract_id'])
			contract_user = contract.user
			current_user = User.find_by_id(data['current_user'])
			
			NotificationMailer.send_reject_contract_notification(contract_user, current_user, contract).deliver!
		elsif data['type'] == "remind_contract"
			EmailRequestService.new(data, 'Contract').remind
		elsif data['type'] == "Welcome_email"
			user = User.find_by_id(data['user_id'])
			if user.present?
				UserMailer.welcome_email(user).deliver!
			end
		elsif data['type'] == "send_invoice"
			EmailRequestService.new(data, 'Invoice').process
		elsif data['type'] == "new_signup_notify_admin"
			new_user = User.find_by_id(data["current_user_id"])
			session_activity = new_user.session_activities.last
			NotificationMailer.new_signup_notify_admin(new_user, session_activity).deliver!
		end
	end
end
