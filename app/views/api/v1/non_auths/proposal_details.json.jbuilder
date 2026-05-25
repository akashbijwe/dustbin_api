json.status "success"
json.code 200
json.message "Proposal details using non-auth method"
json.data do
	json.partial! "/api/v1/proposals/common", proposal: @proposal
	json.client do
		json.partial! "/api/v1/clients/common", client: @proposal.client
	end

	sender = @proposal.client.user
	json.sender do
		json.name sender.full_name
		json.slug sender.slug
	end
end
