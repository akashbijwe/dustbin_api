if @versions.present?
	json.status "success"
	json.code 200
	json.message "Proposal versions details"
	json.data @versions do |version|
		json.(version, :id, :proposal_id, :object, :object_changes, :item_versions, :picture_versions)
	end
	json.partial! "/api/v1/proposals/pagination", current_page: @current_page, total_pages: @total_pages
else
	json.status "error"
	json.code 204
	json.message ['No Proposal Versions found']
	json.data []
end
