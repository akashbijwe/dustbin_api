if @projects.present?
	json.status "success"
	json.code 200
	json.message "Project details"
	json.data do
		json.projects @projects do |project|
			json.id project.id
			json.proposal do
				json.partial! "/api/v1/proposals/common", proposal: project.proposal
			end
		end
	end
	json.partial! "/api/v1/proposals/pagination", current_page: @current_page, total_pages: @total_pages
else
	json.status "error"
	json.code 204
	json.message "No Project details found"
	json.data []
end
