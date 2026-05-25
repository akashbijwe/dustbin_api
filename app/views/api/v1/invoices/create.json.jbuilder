if @invoice.errors.empty?
	json.status "success"
	json.code 200
	json.message "Invoice created successfully"
	json.data do
		json.partial! "/api/v1/invoices/common", invoice: @invoice, return_item: true
	end
else
	json.status "error"
	json.code 422
	json.message @invoice.errors.messages
	json.data []
end
