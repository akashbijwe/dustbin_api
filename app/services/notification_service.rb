class NotificationService

	def initialize(data)
		@record = Object.const_get(data['note_type']).find_by_id(data['note_type_id'])
		@current_user_id = data['current_user']
		
		@note_type_id = @record.id
		@note_for = data['note_type']
		@action = data['action']

		@actor_id = nil
		@actor_email = nil
		@note_text = ""

		if @current_user_id.present?
			@current_user = User.find_by_id(@current_user_id)
			@actor_id = @current_user.id
			@actor_email = @current_user.email
		end

		primary_contact = @record.client.primary_contact_information

		if ['Contract', 'Invoice'].include?(@note_for.to_s)
			if ["send_contract", "send_remind", "send_invoice"].include?(@action.to_s) 
				@reciepient_id = nil
				@reciepient_email = primary_contact.email
				target_client = User.find_by_email(@reciepient_email)
				if target_client.present?
					@reciepient_id = target_client.id
				end
			else
				@actor_email = primary_contact.email unless @actor_email.present?
				@reciepient_id = @record.user_id
				@reciepient_email = @record.user.email
			end
		end
	end

	def set_notification
		empty_note = true
		# Specific condition to for view notification
		if @record.class.name.to_s == "Contract" && @action == "view"
			empty_note = Notification.where("note_type_id = ? and action = ?", @record.id, "view").empty?
		end

		if empty_note
			Notification.new(note_type: @note_for, note_type_id: @note_type_id, actor_id: @actor_id, actor_email: @actor_email, reciepient_id: @reciepient_id, reciepient_email: @reciepient_email, action: @action, note_text: @note_text).save!
		end
	end
end