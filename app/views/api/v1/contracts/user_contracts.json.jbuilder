json.client_exist current_user.clients.present?
if @contracts.present?
	json.status "success"
	json.code 200
	json.message "Contracts found"
	json.data @contracts do |contract|
		json.id contract.id
		json.project_name contract.project_name.to_s.titleize
		json.client_id contract.client_id
		json.client_slug contract.client.slug
		json.status contract.status
		json.created_at contract.created_at
		json.slug contract.slug
		json.start_date contract.start_date
		json.end_date contract.end_date
		json.current_visited_tab contract.current_visited_tab

		client = contract.client
		json.client do
			json.business_name contract.user_id == current_user.id ? client.business_name.to_s.titleize : "You"
			json.short_name get_short_name(client.business_name.to_s)
		end
	end
	json.partial! "/api/v1/proposals/pagination", current_page: @current_page, total_pages: @total_pages
else
	json.status "error"
	json.code 204
	json.message ["No contract found"]
	json.data []
end
