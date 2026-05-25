if enum_for == 'item'
	json.item do
		json.cost_on Item.cost_ons.keys do |cost_on|
			if ['fixed_price', 'unit', 'per_hour'].include?(cost_on)
				json.name cost_on.gsub("_"," ").titleize
				json.value cost_on
				json.selected model.items do |item|
					json.item_id item.id
					json.selected item.send("cost_on_"+"#{cost_on}?")
				end
			end
		end
	end
end

if enum_for == "tax"
	json.tax do
		json.tax_type Tax.tax_types.keys do |tax_type|
			json.name tax_type.gsub("_", "").titleize
			json.value tax_type
			json.selected model.taxes do |tax|
					json.tax_id tax.id
					json.selected tax.send("#{tax_type}?")
				end
		end

		json.tax_name Tax.names.keys do |tax_name|
			json.name tax_name.gsub("_", "").upcase
			json.value tax_name
			json.selected model.taxes do |tax|
				json.tax_id tax.id
				json.selected tax.send("#{tax_name}?")
			end
		end

	end
end