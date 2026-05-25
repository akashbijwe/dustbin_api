json.status "success"
json.code 200
json.message "User data updated successfully"
json.data do
	json.partial! "/api/v1/users/common", user: current_user, org: @org, sign: @sign, logo: @logo, term: @term
end
