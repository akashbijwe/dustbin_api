json.proposal do
	json.payment_modes Proposal.payment_modes.keys do |mode|
		json.name mode.gsub("_", " ").titleize
		json.value mode
		json.selected proposal.send("payment_mode_"+"#{mode}?")
	end
	json.payment_terms Proposal.payment_terms.keys do |term|
		json.name term.gsub("_", " ").titleize
		json.value term
		json.selected proposal.send("payment_term_"+"#{term}?")
	end
end
json.item do
	json.cost_on Item.cost_ons.keys do |cost_on|
		if cost_on == "unit"
			next
		end
		json.name cost_on.gsub("_"," ").titleize
		json.value cost_on
		json.selected proposal.items do |item|
			json.item_id item.id
			json.selected item.send("cost_on_"+"#{cost_on}?")
		end
	end
end
