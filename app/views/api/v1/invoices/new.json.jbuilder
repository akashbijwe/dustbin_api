json.status 'success'
json.code 200
json.message 'Invoice initialization'
json.data do
	json.partial! "/api/v1/invoices/common", invoice: @invoice, return_item: false

	json.items [@items] do |item|
		json.id item.id
		json.description item.description
		json.quantity item.quantity
		json.cost_on item.cost_on
		json.cost_per item.cost_per
		json.itemable_type item.itemable_type
		json.itemable_id item.itemable_id
		json.total_cost item.total_cost

		json.taxes [item.taxes.new] do |tax|
			json.id tax.id
			json.name tax.name
			json.tax_type tax.tax_type
			json.amount tax.amount
			json.tax_amt tax.tax_amt
			json.taxable_id tax.taxable_id
			json.taxable_type tax.taxable_type
		end
		json.partial! "api/v1/invoices/enum", model: item, enum_for: 'tax'
	end

	json.tax_level 'invoice'
	json.tax_level_list ['no_tax', 'invoice', 'item']


	json.partial! "api/v1/invoices/enum", model: @invoice, enum_for: 'item'

end
