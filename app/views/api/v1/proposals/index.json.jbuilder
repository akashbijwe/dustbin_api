if @proposals.present?
	json.status "success"
	json.code 200
	json.message "Proposals found"
	json.data @proposals do |proposal|
		json.partial! "/api/v1/proposals/common", proposal: proposal
	end
	json.partial! "/api/v1/proposals/pagination", current_page: @current_page, total_pages: @total_pages
else
	json.status "error"
	json.code 204
	json.message ["No proposal found"]
	json.data []
end
