if @code.present?
	if @code.errors.empty? && @sms_gateway_response[0].to_s.strip != 'error'
		json.status "success"
		json.code 200
		json.message "Verification code sent successfully."
		json.data do
			if Rails.env.to_s == "production"
				json.(@code, :id, :status, :mobile_number, :medium, :gateway_response, :expire_at)
			else
				json.(@code, :id, :status, :mobile_number, :medium, :gateway_response, :expire_at, :otp)
			end
		end
	elsif @sms_gateway_response[0] == 'error'
		json.status @sms_gateway_response[0].to_s.strip
		json.code 422
		json.message [@sms_gateway_response[2].to_s.strip]
		json.data []
	else
		json.status "error"
		json.code 422
		json.message [@code.errors.messages]
		json.data []
	end
else
	json.status "error"
	json.code 422
	json.message [@message]
	json.data []
end
