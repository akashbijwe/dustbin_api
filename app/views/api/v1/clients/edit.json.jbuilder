json.status "success"
json.code 200
json.message "Client details loaded successfully"
json.data do
	json.partial! "/api/v1/clients/common", client: @client
end
