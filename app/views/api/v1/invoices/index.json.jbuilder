json.client_exist current_user.clients.present?
if @invoices.present?
	json.status "success"
	json.code 200
	json.message "Invoice details"
	json.data @invoices do |invoice|
		json.id invoice.id
		json.slug invoice.slug
		json.client_id invoice.client_id
		json.client_slug invoice.client.slug
		json.created_at invoice.created_at
		json.status invoice.status
		json.current_visited_tab invoice.current_visited_tab
		json.invoice_num invoice.invoice_num
		json.total_amount invoice.total_amount

		user_type = invoice.user_id == current_user.id

		json.type_of_user user_type ? 'User' : 'Client'

		client = invoice.client
		json.client do
			json.business_name user_type ? client.business_name.to_s.titleize : "You"
			json.short_name get_short_name(client.business_name.to_s)
		end

		json.sent_by invoice.user.full_name.to_s.titleize
		json.sent_to invoice.client.business_name.to_s.titleize
	end
	json.partial! "/api/v1/proposals/pagination", current_page: @current_page, total_pages: @total_pages
else
	json.status "error"
	json.code 204
	json.message "You dont have invoice yet."
	json.data []
end

