if @contract.errors.empty?
	json.status "success"
	json.code 200
	json.message "Contract Rejected successfully."
	json.data do
		json.id @contract.id
		json.reason @contract.reason
		json.reason_details @contract.reason_details
	end
else
	json.status "error"
	json.code 422
	json.message [@contract.errors.messages]
	json.data []
end
