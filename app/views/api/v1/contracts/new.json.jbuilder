json.status "success"
json.code 200
json.message "Contract initialized"
json.data do
	json.partial! "/api/v1/contracts/common", contract: @contract
	json.partial! "/api/v1/contracts/enum_list", contract: @contract
end
