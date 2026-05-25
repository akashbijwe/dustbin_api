json.status "success"
json.code 200
json.message "Proposal For edit"
json.data do
	json.partial! "/api/v1/client_interfaces/common", proposal: @proposal
	json.partial! "/api/v1/proposals/enum_list", proposal: @proposal

	json.client do
		json.partial! "/api/v1/client_interfaces/clients", client: @proposal.client
	end

	sender = @proposal.sender
	json.sender do
		json.name sender.full_name
		json.slug sender.slug
	end
end
