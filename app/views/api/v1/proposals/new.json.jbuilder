json.status "success"
json.code 200
json.message "Proposal initialized"
json.data do
	json.partial! "/api/v1/proposals/common", proposal: @proposal
	json.partial! "/api/v1/proposals/enum_list", proposal: @proposal
end
