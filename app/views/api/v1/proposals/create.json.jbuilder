if @proposal.errors.empty?
	json.status "success"
	json.code 200
	json.message "Proposal created successfully."
	json.data do
		json.partial! "/api/v1/proposals/common", proposal: @proposal
	end
else
	json.status "error"
	json.code 422
	json.message [@proposal.errors.messages]
	json.data []
end
