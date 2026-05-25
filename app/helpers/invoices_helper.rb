module InvoicesHelper

	def find_tax_level(invoice)
		level = "no_tax"
		if invoice.taxes.present?
			return "invoice"
		end
		invoice.items.each do |item|
			if item.taxes.present?
				level = "item"
				break
			end
		end
		return level
	end
end
