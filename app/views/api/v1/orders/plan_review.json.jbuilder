json.status "success"
json.code 200
json.message "Invoice details"
json.data do
	json.id @plan.id
	json.slug ""
	json.name @plan.name
	json.pack_type @plan.pack_type
	json.price_unit @plan.price_unit
	json.price @plan.price
	json.contract_count @plan.contract_count
	json.expiry @plan.expiry
	json.expiry_unit @plan.expiry_unit
end