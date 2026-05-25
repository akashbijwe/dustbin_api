if @contract.errors.empty?
	json.status "success"
	json.code 200
	json.message "Contract updated successfully."
	json.data do
		if @can_update
			json.partial! "/api/v1/contracts/common", contract: @contract
		else
			json.note "Please check your contract status. only Draft, Negotate status contract allowed to update."
		end
	end
else
	json.status "error"
	json.code 422
	json.message [@contract.errors.messages]
	json.data []
end
