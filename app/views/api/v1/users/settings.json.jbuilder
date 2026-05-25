json.status "success"
json.code 200
json.message "Current User profile Information"
json.data do
	json.partial! "/api/v1/users/common", user: @user, org: @org, sign: @sign, logo: @logo, term: @term
end
