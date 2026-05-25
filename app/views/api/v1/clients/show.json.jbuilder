if @client.present?
	json.status "success"
	json.code 200
	json.message "Client details"
	json.data do
		json.partial! "/api/v1/clients/common", client: @client
		
		contracts = @client.contracts.active_contracts
		json.contract_exist contracts.present?
		json.contracts contracts do |contract|
			json.id contract.id
			json.slug contract.slug
			json.project_name contract.project_name.to_s.titleize
			json.status contract.status
			json.created_at contract.created_at
		end

		invoices = @client.invoices.active
		json.invoice_exist invoices.present?
		json.invoices invoices do |invoice|
			json.id invoice.id
			json.slug invoice.slug
			json.client_name @client.business_name.to_s.titleize
			json.status invoice.status
			json.created_at invoice.created_at
			json.issue_date invoice.issue_date
			json.invoice_num invoice.invoice_num
			json.total_amount invoice.total_amount

			json.sent_by invoice.user.full_name.to_s.titleize
			json.sent_to invoice.client.business_name.to_s.titleize
		end
	end
end
