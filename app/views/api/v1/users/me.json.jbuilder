json.status "success"
json.code 200
json.message "Current User Session Information"
json.data do
	json.id current_user.id
	json.email current_user.email
	json.full_name current_user.full_name
	json.role current_user.role
	json.contact_num current_user.contact_num
	json.slug current_user.slug
	json.created_at current_user.created_at
	json.updated_at current_user.updated_at
	json.mobile_verified current_user.is_mobile_verified?
	json.email_verified current_user.is_email_verified?
	json.profile_completed current_user.profile_completed?
	logo = current_user.user_logo
	json.logo logo.present? ? logo.photo_url : ""

	json.short_name get_short_name(current_user.full_name.to_s)

	json.unread_notification_count @unread_notification_count

	json.current_time Time.now

	json.contracts_count current_user.contracts_count.to_i

	json.notifications @notifications do |note|
		json.id note.id
		json.note_type note.note_type
		json.note_type_id note.note_type_id
		json.actor_id note.actor_id
		json.actor_email note.actor_email
		json.reciepient_id note.reciepient_id
		json.reciepient_email note.reciepient_email
		json.action note.action
		json.created_at note.created_at
		json.status note.status

		# slug of record
		record = find_object(note)
		if note.note_type.to_s == "Contract"
			json.client_slug record.present? ? record.client.slug : ''
			json.contract_slug record.present? ? record.slug : ''
			json.contract_name record.project_name
			json.client_name record.client.business_name
		elsif note.note_type.to_s == "Invoice"
			json.client_slug record.present? ? record.client.slug : ''
			json.client_name record.client.business_name
			json.invoice_slug record.present? ? record.slug : ''
			json.invoice_num record.invoice_num
		end
	end
end
