if @invoices.present?
	json.status "success"
	json.code 200
	json.message "invoice details"
	json.data do
		json.invoices @invoices do |invoice|
			json.(invoice, :id, :client_id, :user_id, :total_amount, :items)
		end
	end
	json.partial! "/api/v1/proposals/pagination", current_page: @current_page, total_pages: @total_pages
else
	json.status "error"
	json.code 204
	json.message "No invoice details found"
	json.data []
end
