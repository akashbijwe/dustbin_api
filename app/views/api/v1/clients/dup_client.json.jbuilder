if @dup_client.errors.empty?
	json.status "success"
	json.code 200
	json.message "Client cloned successfully"
	json.data do
		json.partial! "/api/v1/clients/common", client: @dup_client
	end
else
	json.status "error"
	json.code 422
	json.message @dup_client.errors.messages
	json.data []
end
