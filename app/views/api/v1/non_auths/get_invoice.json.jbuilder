if @invoice.present?
	json.status "success"
	json.code 200
	json.message "Invoice details"
	json.data do
		json.partial! "/api/v1/invoices/common", invoice: @invoice, return_item: true

		client = @invoice.client
		json.client do
			json.id client.id
			json.slug client.slug
			json.business_name client.business_name
			json.address client.full_address
			json.tax_id_type client.tax_id_type
			json.tax_id_number client.tax_id_number

			json.contact client.contacts do |contact|
				json.id contact.id
				json.name contact.name
				json.email contact.email
				json.mobile_number contact.mobile_number
				json.primary_contact contact.primary_contact
			end
		end


		user = @invoice.user
		json.user do
			json.name user.first_name
			json.address user.full_address
			if user.organization.present?
				json.tax_id_type user.organization.tax_id_type
				json.tax_id_number user.organization.tax_id_number
			else
				json.tax_id_type ""
				json.tax_id_number ""
			end
		end

		json.taxes @invoice.taxes do |tax|
			json.id tax.id
			json.name tax.name
			json.tax_type tax.tax_type
			json.tax_amt tax.tax_amt
			json.total_amount tax.amount
		end

		json.picture_id @invoice.picture_id
		json.logo_url @invoice.logo_url

		json.tax_level find_tax_level(@invoice)
		json.tax_level_list ['no_tax', 'invoice', 'item']


		json.partial! "api/v1/invoices/enum", model: @invoice, enum_for: 'tax'
	end
else
	json.status "error"
	json.code 204
	json.message ["No invoice found"]
	json.data []
end
