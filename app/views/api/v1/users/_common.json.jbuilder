json.user do
	json.id user.id
	json.email user.email
	json.full_name user.full_name
	json.role user.role
	json.contact_num user.contact_num
	json.slug user.slug
	json.created_at user.created_at
	json.updated_at user.updated_at
	json.mobile_verified user.is_mobile_verified?
	json.email_verified user.is_email_verified?

	profile = user.pictures.profile.first
	json.profile_id profile.try(:id)
	json.profile_photo_url profile.try(:photo_url)
end

json.organization do
	if org.present?
		json.id org.id
		json.name org.name
		json.address org.address
		json.pin_code org.pin_code
		json.city org.city
		json.state org.state
		json.country org.country
		json.tax_id_type org.tax_id_type
		json.tax_id_number org.tax_id_number
		json.org_type org.org_type
		json.date_of_birth org.date_of_birth
	end
end

json.signature do
	if sign.present?
		json.id sign.id
		json.created_by_dustbin sign.created_by_dustbin
		json.sign_date sign.sign_date
		json.authorized_person_name sign.authorized_person_name
		json.authorized_person_type sign.authorized_person_type
		json.resource_class sign.resource_class
		pic = sign.picture
		json.picture do
			if pic.present?
				json.id pic.id
				json.name pic.name
				json.photo_url convert_sign_to_base64(pic.photo_url)
			end
		end
	end
end

json.logo do
	if logo.present?
		json.id logo.id
		json.name logo.name
		json.photo_url logo.photo_url
		json.created_at logo.created_at
	end
end

json.brand do
	json.theme_code user.theme_code
end

json.term do
	if term.present?
		json.id term.id
		json.data_html term.data_html
		json.status term.status
	end
end
