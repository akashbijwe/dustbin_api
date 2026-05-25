class EmailRequestService
	def initialize(params, class_name)

		@class_name = class_name
		@params = params
		@current_user = User.find_by_id(@params['user_id'])
		@client = @current_user.clients.find_by_id(@params['client_id'])

		@object_class = @client.send((@class_name.to_s+"s").downcase.to_sym).find_by_id(@params['object_id'])
		
		if @params['type'] == "remind_contract"
			@contact_emails = @client.contacts.pluck(:email)
			@subject = @body = @cc = ""
		else
			if @params['email']['contact_ids'].present?
				@contact_emails = @client.contacts.where("id IN (?)", @params['email']['contact_ids']).pluck(:email)
			elsif @params['email']['to'].present?
				@contact_emails = @params['email']['to']
			end

			@subject = @params['email']['subject']
			@body = @params['email']['body']
			if @params['email']['cc'].present?
				@cc = @params['email']['cc'].map!{|c| c.strip}
				if @params['email']['cc'].class.name == "Array"
					@cc = @cc.join(",")
				end
			end
		end

		@from = @current_user.email
		@to = @contact_emails.class.name == "Array" ? @contact_emails.join(",") : @contact_emails
 		
 	end

	def process
		unless @contact_emails.empty?
			@object_class.update(status: Object.const_get(@class_name).statuses['sent'], authorized_emails: @contact_emails, sender_id: @current_user.id)
			@email = @object_class.emails.build({subject: @subject, body: @body, to: @to, from: @from, cc: @cc, bcc: nil})
			@email.save
			if @params['type'] == "send_contract" 
				UserMailer.send_client_contract(@current_user, @client, @object_class, @email).deliver!
				UserMailer.send_email_contract_confirmation(@current_user, @client, @object_class).deliver!
			elsif @params['type'] == "send_invoice"
				UserMailer.send_invoice_to_client(@current_user, @client, @object_class, @email).deliver!
			end
		end
	end

	def remind
		@email = @object_class.emails.build({subject: @subject, body: @body, to: @to, from: @from, cc: @cc, bcc: nil})
		@email.save
		UserMailer.send_reminder_of_contract_to_client(@current_user, @client, @object_class, @email).deliver!
	end
end
