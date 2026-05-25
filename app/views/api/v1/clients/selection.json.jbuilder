if @clients.present? || @projects.present?
	json.status "success"
	json.code 200
	json.message "Client and project list"
	json.data do

		json.client @clients do |client|
			json.(client, :id, :business_name, :slug)
			json.short_name get_short_name(client.business_name.to_s)
		end
	end
else
	json.status "error"
	json.code 204
	json.message 'No clients or projects found'
	json.data []
end
