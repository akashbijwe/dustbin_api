json.status "success"
json.code 200
json.message "Contract details using non-auth method"
json.data do
	json.id @contract.id
	json.project_name @contract.project_name
	json.start_date @contract.start_date
	json.end_date @contract.end_date
	json.billing @contract.billing
	json.billing_start_milestone @contract.billing_start_milestone
	json.billing_end_milestone @contract.billing_end_milestone
	json.deposite_required @contract.deposite_required
	json.deposite_type @contract.deposite_type
	json.deposite_amt @contract.deposite_amt
	json.client_id @contract.client_id
	json.status @contract.status
	json.deleted @contract.deleted
	json.slug @contract.slug
	json.reason @contract.reason
	json.reason_details @contract.reason_details
	json.mobile_verified @contract.mobile_verified?
	json.terms_by @contract.terms_by
	json.modification_access @modification_access.present?
	json.total_amount @contract.total_amount

	json.client_signature_verified @contract.client_sign.present?
	json.contractor_signature_verified @contract.contractor_sign.present?
	if current_user.present?
		json.profile_completed current_user.profile_completed?
	end

	logo_url = ''
	logo = @contract.picture
	if logo.present? && logo.name == "LOGO"
		logo_url = logo.photo_url
	end
	json.logo_url logo_url

	if current_user.present?
		json.type_of_user user_type = @contract.user_id == current_user.id ? 'User' : 'Client'
	end

	json.items @contract.items.order('id asc') do |item|
		json.id item.id
		json.description item.description
		json.quantity item.quantity
		json.cost_on item.cost_on
		json.cost_per item.cost_per
		json.itemable_type item.itemable_type
		json.itemable_id item.itemable_id
		json.total_cost item.total_cost
	end

	client = @contract.client
	json.client do
		json.(client, :id, :business_name, :address, :pin_code, :state, :city, :country, :tax_id_type, :tax_id_number, :user_id, :slug, :contacts)
	end

	contractor = @contract.user
	json.contractor do
		json.(contractor, :id, :first_name, :last_name, :email, :contact_num, :organization)
	end

	json.user do
		if current_user.present?
			json.(current_user, :id, :first_name, :last_name, :email, :contact_num, :organization)
		end
	end


	signs = @contract.e_signs
	json.e_sign signs do |sign|
		json.type sign.authorized_person_type
		json.created_by_dustbin sign.created_by_dustbin
		if sign.picture
			json.url sign.picture.photo_url.present? ? convert_sign_to_base64(sign.picture.photo_url) : convert_sign_to_base64(sign.picture.manual_link)
		else
			json.url nil
		end
		json.e_sign_date sign.sign_date
	end

	user_sign = current_user.present? ? current_user.e_signs.user.active.first : nil
	json.user_e_sign do
		if user_sign.present?
			json.type user_sign.authorized_person_type
			json.created_by_dustbin user_sign.created_by_dustbin
			if user_sign.picture
				json.url convert_sign_to_base64(user_sign.picture.photo_url)
			else
				json.url nil
			end
			json.e_sign_date user_sign.sign_date
		end
	end


	json.contract_history do
		json.contractor do
			json.contractor_name @contract.user.full_name
			json.created_date @contract.created_at

			contractor_sign = @contract.contractor_sign
			json.contractor_sign_date contractor_sign.sign_date if contractor_sign

			email = @contract.last_email
			json.email_sent_date email.created_at if email

			if contractor_sign.present?
				otp = contractor_sign.verified_otp
				json.otp_verified otp.present?
				json.otp_verified_date otp.verified_date if otp
			end
		end

		json.client do
			client_sign = @contract.client_sign
			json.client_name @contract.client.primary_contact_information.try(:name)
			json.client_sign_date @contract.client_sign.sign_date if client_sign
			if client_sign.present?
				otp = client_sign.verified_otp
				json.otp_verified otp.present?
				json.otp_verified_date otp.verified_date if otp
			end
			json.action_taken_date @contract.status_recieved_date
		end
	end

	json.reason_data do
		json.reason Contract.reasons.keys do |reason|
			json.name reason.gsub("_", " ").titleize
			json.value reason
		end
	end

	json.settings @contract.settings.order("id asc") do |setting|
		json.key setting.key
		json.value setting.value
		json.text setting.text
		json.key1 setting.key1
		json.value1 setting.value1
		json.text1 setting.text1
		json.default_key_type1 setting.default_key_type1
	end
	
	term = @contract.term
	if term.present?
		json.term do
			json.id term.id
			json.data_html term.data_html
			json.status term.status
		end
	end
end
