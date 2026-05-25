json.status "success"
json.code 200
json.message "Contract For edit"
json.data do
	if Contract.statuses[@contract.status] == Contract.statuses['rejected']
		json.status @contract.status
		json.reson @contract.reason
		json.details @contract.reason_details
		json.note "Your contract is rejected by client. please copy this contract by clicking duplicate link and create new Contract and proceed. Thank You."
	elsif Contract.statuses[@contract.status] == Contract.statuses['sent']
		json.note "Your Contract status is sent. You can not edit this Contract till client action."
	elsif Contract.statuses[@contract.status] == Contract.statuses['approved']
		json.note "Your Contract status is Approved. You are not suppose to change anything on this contract."
	else
		json.partial! "/api/v1/contracts/common", contract: @contract
		json.partial! "/api/v1/contracts/enum_list", contract: @contract
	end
end
