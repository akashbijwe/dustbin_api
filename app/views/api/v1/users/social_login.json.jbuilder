if @response && @user.present? && @access_token.present?
	json.access_token @access_token.token
	json.refresh_token @access_token.refresh_token
	json.token_type 'Bearer'
	json.expires_in @access_token.expires_in
	json.created_at @access_token.created_at
	json.status_code 200
	json.message "Signed in successfully."

	json.results do
		json.id @user.id
		json.email @user.email
		json.created_at @user.created_at
		json.first_name @user.first_name
		json.last_name @user.last_name
		json.role @user.role
		json.contact_num @user.contact_num
		json.provider @user.provider
		json.uid @user.uid
		json.token @user.token
		json.expires_at @user.expires_at
		json.expires @user.expires
		json.refresh_token @user.refresh_token
	end
else
	json.error do
		if @error.present?
			message = @error
		else
			message = @response['error_description']
		end
		json.message message
		json.error_code 422
	end
	json.status 'unprocessable_entity'
end
