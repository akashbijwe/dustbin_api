json.status "success"
json.code 200
json.message "Trash Details"
json.data do
	json.clients @clients do |client|
		json.id client.id
		json.slug client.slug
		json.business_name client.business_name
		json.created_at client.created_at
		json.deleted_at client.updated_at
		json.class_name client.class.name
	end

	json.contracts @contracts do |contract|
		json.id contract.id
		json.slug contract.slug
		json.project_name contract.project_name
		json.created_at contract.created_at
		json.deleted_at contract.updated_at
		json.class_name contract.class.name
	end
end
