json.status "success"
json.code 200
json.message "Proposal show"
json.data do
	json.partial! "/api/v1/proposals/common", proposal: @proposal
	json.client do
		json.partial! "/api/v1/clients/common", client: @proposal.client
	end
end
