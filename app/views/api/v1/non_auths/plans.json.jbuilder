json.status "success"
json.code 200
json.message ['Plans details']
json.data do

	json.beginner Plan.beginner do |b_plan|
		json.id b_plan.id
		json.name b_plan.name
		json.pack_type b_plan.pack_type
		json.price_unit b_plan.price_unit
		json.price b_plan.price
		json.contract_count b_plan.contract_count
		json.expiry b_plan.expiry
		json.expiry_unit b_plan.expiry_unit
	end

	json.pro Plan.pro do |pro_plan|
		json.id pro_plan.id
		json.name pro_plan.name
		json.pack_type pro_plan.pack_type
		json.price_unit pro_plan.price_unit
		json.price pro_plan.price
		json.contract_count pro_plan.contract_count
		json.expiry pro_plan.expiry
		json.expiry_unit pro_plan.expiry_unit
	end
end