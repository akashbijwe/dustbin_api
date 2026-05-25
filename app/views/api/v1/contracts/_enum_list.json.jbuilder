json.contract do
	json.billing Contract.billings.keys do |bill|
		json.name bill.gsub("_", " ").titleize
		json.value bill
		json.selected contract.send("billing_"+"#{bill}?")
	end
end

json.item do
	json.cost_on Item.cost_ons.keys do |cost_on|
		if ['fixed_price', 'unit', 'per_hour'].include?(cost_on)
			json.name cost_on.gsub("_"," ").titleize
			json.value cost_on
			json.selected contract.items do |item|
				json.item_id item.id
				json.selected item.send("cost_on_"+"#{cost_on}?")
			end
		end

	end
end
