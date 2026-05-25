if @invoice.errors.empty?
	json.status "success"
	json.code 200
	json.message "Invoice updated successfully"
	json.data do
		json.partial! "/api/v1/invoices/common", invoice: @invoice, return_item: true

		json.taxes @invoice.taxes do |tax|
			json.id tax.id
			json.name tax.name
			json.tax_type tax.tax_type
			json.tax_amt tax.tax_amt
			json.total_amount tax.amount
		end
	end
else
	json.status "error"
	json.code 422
	json.message @invoice.errors.messages
	json.data []
end
