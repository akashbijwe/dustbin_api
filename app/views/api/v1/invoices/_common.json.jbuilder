json.id invoice.id
json.user_id invoice.user_id
json.client_id invoice.client_id
if invoice.client.present?
	json.client_slug invoice.client.slug
end
json.slug invoice.slug
json.total_amount invoice.total_amount
json.paid_amt invoice.paid_amt
json.unpaid_amt invoice.unpaid_amt
json.discount_type invoice.discount_type
json.discount_amt invoice.discount_amt
json.total_discount_amt invoice.total_discount_amt
json.note invoice.note
json.issue_date invoice.issue_date.present? ? invoice.issue_date.strftime("%m/%d/%Y") : Time.now.strftime("%m/%d/%Y")
json.status invoice.status
json.current_visited_tab invoice.current_visited_tab
json.invoice_num invoice.invoice_num
json.sub_total invoice.sub_total

if return_item
	json.items invoice.items.order('id asc') do |item|
		json.id item.id
		json.description item.description
		json.quantity item.quantity.to_f > 0 ? item.quantity : 1
		json.cost_on item.cost_on
		json.cost_per item.cost_per
		json.itemable_type item.itemable_type
		json.itemable_id item.itemable_id
		json.total_cost item.total_cost

		if item.taxes.present?
			json.taxes item.taxes do |tax|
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
	end
end