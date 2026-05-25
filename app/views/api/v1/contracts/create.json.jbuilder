if @contract.errors.empty?
	json.status "success"
	json.code 200
	json.message "Contract created successfully."
	json.data do
		json.partial! "/api/v1/contracts/common", contract: @contract
	end
else
	json.status "error"
	json.code 422
	json.message [@contract.errors.messages]
	json.data []
end
