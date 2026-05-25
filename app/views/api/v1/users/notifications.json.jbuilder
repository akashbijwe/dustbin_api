if @notifications.present?
	json.status "success"
	json.code 200
	json.message "notifications"
	json.data @notifications do |note|
		json.id note.id
		json.note_type note.note_type
		json.note_type_id note.note_type_id
		json.actor_id note.actor_id
		json.actor_email note.actor_email
		json.reciepient_id note.reciepient_id
		json.reciepient_email note.reciepient_email
		json.action note.action
		json.status note.status
		json.created_at note.created_at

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
	json.partial! "/api/v1/users/pagination", current_page: @current_page, total_pages: @total_pages
else
	json.status "error"
	json.code 204
	json.message "You dont have notifications yet."
	json.data []
end