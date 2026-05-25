if @client.errors.empty?
	json.status "success"
	json.code 200
	json.message "Client updated successfully"
	json.data do
		json.partial! "/api/v1/clients/common", client: @client
	end
else
	json.status "error"
	json.code 422
	json.message @client.errors.messages
	json.data []
end
