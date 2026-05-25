if @contracts.present?
	json.status "success"
	json.code 200
	json.message "contracts found"
	json.data @contracts do |contract|
		json.partial! "/api/v1/contracts/common", contract: contract
	end
	json.partial! "/api/v1/proposals/pagination", current_page: @current_page, total_pages: @total_pages
else
	json.status "error"
	json.code 204
	json.message ["No contract found"]
	json.data []
end
