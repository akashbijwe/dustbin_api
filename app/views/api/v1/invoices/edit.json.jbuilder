json.status "success"
json.code 200
json.message "invoice details loaded successfully"
json.data do
	json.partial! "/api/v1/invoices/common", invoice: @invoice, return_item: true
	json.taxes @invoice.taxes do |tax|
		json.id tax.id
		json.name tax.name
		json.tax_type tax.tax_type
		json.tax_amt tax.tax_amt
		json.total_amount tax.amount
	end
	
	json.tax_level find_tax_level(@invoice)
	json.tax_level_list ['no_tax', 'invoice', 'item']

	json.partial! "api/v1/invoices/enum", model: @invoice, enum_for: 'item'
end
