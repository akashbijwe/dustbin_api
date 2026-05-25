class UserMailer < ActionMailer::Base
	helper MailersHelper
	default from: "Dustbin.work <noreply@dustbin.work>"

	def reset_password(user, token)
		@user = user
		@url = "#{ENV['dustbin_work_host']}/home/recoverpassword/#{token}"
		mail(to: user.email, subject: "Reset your dustbin.work Password")
	end

	def send_client_proposal(user, client, proposal, contact_emails, subject, body)
		@user = user
		@client = client
		@proposal = proposal
		emails = contact_emails
		@body = body
		mail(bcc: emails, subject: subject.to_s)
	end

	def resend_confirmation_mail(user, token)
		@user = user
		@token = token
		@url = ENV['dustbin_work_host']+"/common/email-verify/"+@token
		mail(to: user.email, subject: "Dustbin Account Confirmation")
	end

	def send_client_contract(user, client, contract, email)
		@user = user
		@client = client
		@contract = contract
		emails = email.to.to_s.split(",")
		cc = email.cc.to_s.split(",")
		@body = email.body
		@date = email.created_at
		@primary_contract = @client.primary_contact_information
		mail(to: emails, cc: cc ,subject: "#{@client.business_name.to_s.titleize} received you contract for #{@contract.project_name.to_s.titleize}")
	end

	def send_email_contract_confirmation(user, client, contract)
		@user = user
		@client = client
		@contract = contract
		@date = @contract.last_email.created_at
		@primary_contract = @client.primary_contact_information
		mail(to: @contract.user.email ,subject: "#{@contract.project_name.to_s.titleize} sent to #{@client.business_name.to_s.titleize}")
	end

	def change_password_notification(user, token=nil)
		@user = user
		@email = @user.email
		@token = token
		@url = "#{ENV['dustbin_work_host']}/home/recoverpassword/#{token}"
		mail(to: @email, subject: "#{@user.first_name.to_s.titleize} your password has been successfully changed.")
	end

	def notify_query_to_admin(query)
		@query = query
		@admins = User.where("role = ?", "admin")
		if @admins.empty?
			@emails = ["vikky.panmand@gmail.com", "mr.akashbijwe@gmail.com"]
		else
			@emails = @admins.pluck(:email)
		end

		mail(to: @emails, subject: "Hey Admin, New Query Raised. ##{query.ticket_id}")
	end

	def notify_query_report_to_guest(query)
		@query = query
		@email = @query.email
		mail(to: @email, subject: "We have received your request. ##{query.ticket_id}")
	end

	def reply_query_report_to_guest(query)
		@email = query.email
		@body = query.posts.last.body
		mail(to: @email, subject: "Dustbin.work << Query Reply : ##{query.ticket_id}")
	end

	def send_reminder_of_contract_to_client(user, client, contract, email)
		@user = user
		@client = client
		@contract = contract
		emails = email.to.to_s.split(",")
		mail(to: emails, subject: "Reminder to contract #{@client.business_name.to_s.titleize} for #{@contract.project_name.to_s.titleize}")
	end

	def welcome_email(user)
		@user = user
		mail(to: @user.email, subject: "Welcome to dustbin.work #{@user.first_name.to_s.titleize}")
	end

	def send_invoice_to_client(user, client, invoice, email)
		@user = user
		@client = client
		@invoice = invoice
		emails = email.to.to_s.split(",")
		cc = email.cc.to_s.split(",")
		@body = email.body
		@date = email.created_at
		@primary_contract = @client.primary_contact_information
		mail(to: emails, cc: cc ,subject: "#{@client.business_name.to_s.titleize} you received an invoice from #{@user.first_name.to_s.titleize}")
	end

	def notify_plan_subscription(order)
		@order = order
		@user = order.user
		@plan_subscription = order.plan_subscription
		@payment = order.payment
		mail(to: @user.email, subject: "Congratulations #{@user.full_name.to_s.titleize}, you are now subscribed to #{@plan_subscription.plan.name.to_s.titleize} plan")
	end
end
