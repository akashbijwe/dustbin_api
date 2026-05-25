if @dup_proposal.errors.empty?
	json.status "success"
	json.code 200
	json.message "Proposal cloned successfully"
	json.data do
		json.partial! "/api/v1/proposals/common", proposal: @dup_proposal
	end
else
	json.status "error"
	json.code 422
	json.message @dup_proposal.errors.messages
	json.data []
end
