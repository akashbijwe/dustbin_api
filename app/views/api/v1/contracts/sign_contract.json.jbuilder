if @e_sign.errors.empty?
	json.status "success"
	json.code 200
	if @flag
		json.message "Signature already done"
	else
		json.message "#{@e_sign.authorized_person_type.to_s} signed successfully."
	end
	json.data do
		json.id @e_sign.id
		json.authorized_person_type @e_sign.authorized_person_type
		json.authorized_person_name @e_sign.authorized_person_name
		json.created_by_dustbin @e_sign.created_by_dustbin
		json.sign_date @e_sign.sign_date
		if @e_sign.picture.present?
			json.signature do
				json.name @e_sign.picture.name
				json.url @e_sign.picture.photo_url.present? ? convert_sign_to_base64(@e_sign.picture.photo_url) : convert_sign_to_base64(@e_sign.picture.manual_link)
			end
		end
	end
else
	json.status "error"
	json.code 422
	json.message [@e_sign.errors.messages]
	json.data []
end
