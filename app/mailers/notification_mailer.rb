class NotificationMailer < ActionMailer::Base
	helper MailersHelper
	default from: "Dustbin.work <noreply@dustbin.work>"

	def send_accept_contract_notification(contract_user, current_user, contract)
		@email = contract_user.email
		@contract = contract
		@client = @contract.client
		@primary_contact = @client.primary_contact_information
		@current_user = current_user
		mail(to: @email, subject: "#{@primary_contact.name.to_s.titleize} approved you contract for #{@contract.project_name.to_s.titleize}")
	end

	def send_reject_contract_notification(contract_user, current_user, contract)
		@email = contract_user.email
		@reason = contract.reason
		@reason_details = contract.reason_details
		@contract = contract
		@client = @contract.client
		@primary_contact = @client.primary_contact_information
		@current_user = current_user
		mail(to: @email, subject: "Contract for #{@contract.project_name.to_s.titleize} is rejected by #{@primary_contact.name.to_s.titleize}")
	end

	def remind_sent_contract()
	end

	def new_signup_notify_admin(user, session_activity)
		@new_user = user
		@session_activity = session_activity
		@admins = User.where("role = ?", "admin")
		if @admins.empty?
			@emails = ["vikky.panmand@gmail.com", "mr.akashbijwe@gmail.com"]
		else
			@emails = @admins.pluck(:email)
		end

		mail(to: @emails, subject: "Alert - New User sign-up in Dustbin.work - #{@new_user.created_at.strftime("%d-%m-%Y").to_s} !!")
	end
end