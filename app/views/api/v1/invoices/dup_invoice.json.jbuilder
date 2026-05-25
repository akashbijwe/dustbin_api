if @new_invoice.present?
	json.status "success"
	json.code 200
	json.message "Invoice clone successfully"
	json.data do
		json.partial! "/api/v1/invoices/common", invoice: @new_invoice, return_item: true
	end
else
	json.status "error"
	json.code 422
	json.message @new_invoice.errors.messages
	json.data []
end
