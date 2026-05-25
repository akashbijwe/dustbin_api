if @activities.present?
	json.status "success"
	json.code 200
	json.message "User activities"
	json.data @activities do |activity|
		json.action action_name(activity.key)
		json.created_at activity.created_at

		trackable_object = get_object(activity.trackable_type, activity.trackable_id)
		owner_object = get_object(activity.owner_type, activity.owner_id)
		recipient_object = get_object(activity.recipient_type, activity.recipient_id)

		json.trackable_data do
			json.trackable_type activity.trackable_type
			json.trackable_id activity.trackable_id
			json.trackable_slug trackable_object.present? ? trackable_object.slug : ""
			json.owner_text text_for(trackable_object)
		end

		json.owner_data do
			json.owner_type activity.owner_type
			json.owner_id activity.owner_id
			json.owner_slug owner_object.present? ? owner_object.slug : ""
			json.owner_text text_for(owner_object)
		end

		json.recipient_data do
			json.recipient_type activity.recipient_type
			json.recipient_id activity.recipient_id
			json.recipient_slug recipient_object.present? ? recipient_object.slug : ""
			json.owner_text text_for(recipient_object)
		end
	end
	json.partial! "/api/v1/users/pagination", current_page: @current_page, total_pages: @total_pages
else
	json.status "error"
	json.code 204
	json.message "You dont have activities yet."
	json.data []
end
