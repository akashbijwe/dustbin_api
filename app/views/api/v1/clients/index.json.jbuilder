if @clients.present?
	json.status "success"
	json.code 200
	json.message "clients details"
	json.data @clients do |client|
		json.id client.id
		json.business_name client.business_name.to_s.titleize
		json.created_at client.created_at
		json.slug client.slug

		json.short_name get_short_name(client.business_name.to_s)
		contracts = client.contracts.active_contracts
		json.contract_exist contracts.present?

		# json.contract do
		# 	json.count client.contracts.size
		# end
	end
	json.partial! "/api/v1/proposals/pagination", current_page: @current_page, total_pages: @total_pages
else
	json.status "error"
	json.code 204
	json.message "You dont have clients yet."
	json.data []
end

