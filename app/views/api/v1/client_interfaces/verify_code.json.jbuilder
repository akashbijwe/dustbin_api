if @code.present?
	if Code.statuses[@code.status] == Code.statuses[:wrong_input]
		json.status "error"
		json.code 422
		json.message ["You have entered wrong OTP."]
	elsif Code.statuses[@code.status] == Code.statuses[:rejected]
		json.status "error"
		json.code 422
		json.message ["You have entered wrong password many times. Please generate new OTP."]
	elsif Code.statuses[@code.status] == Code.statuses[:expired]
		json.status "error"
		json.code 422
		json.message ["You are too late to enter OTP. Your OTP expired. Please generate new OTP."]
	elsif Code.statuses[@code.status] == Code.statuses[:verified]
		json.status "success"
		json.code 200
		json.message ["OTP verified successfully."]
	end

	json.data do
		json.(@code, :id, :status, :mobile_number, :medium, :gateway_response, :expire_at, :unsuccessful_count)
	end
else
	json.status "error"
	json.code 422
	json.message [@message]
	json.data []
end
