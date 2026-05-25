json.id client.id
json.business_name client.business_name
json.address client.address
json.pin_code client.pin_code
json.state client.state
json.city client.city
json.country client.country
json.tax_id_type client.tax_id_type
json.tax_id_number client.tax_id_number
json.user_id client.user_id
json.slug client.slug

json.contacts client.contacts do |contact|
	json.id contact.id
	json.name contact.name
	json.email contact.email
	json.mobile_number contact.mobile_number
	json.primary_contact contact.primary_contact
	if contact.primary_contact.to_s == "NO" && current_user.email == contact.email
		json.access false
		json.alert "You don't have access to update proposal data. please login with primary contact details"
	else
		json.access true
	end
	json.created_at contact.created_at
	json.updated_at contact.updated_at
	json.client_id contact.client_id
end
