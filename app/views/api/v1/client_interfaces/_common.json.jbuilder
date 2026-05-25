json.id proposal.id
json.name proposal.name
json.description proposal.description
json.start_date proposal.start_date
json.end_date proposal.end_date
json.payment_mode proposal.payment_mode
json.payment_mode_start_milestone proposal.payment_mode_start_milestone
json.payment_mode_end_milestone proposal.payment_mode_end_milestone
json.payment_term proposal.payment_term
json.payment_term_start_milestone proposal.payment_term_start_milestone
json.payment_term_end_milestone proposal.payment_term_end_milestone
json.deposite_required proposal.deposite_required
json.deposite_amt proposal.deposite_amt
json.client_id proposal.client_id
json.version proposal.version
json.status proposal.status
json.created_at proposal.created_at
json.slug proposal.slug
json.total_amount proposal.total_amount
json.payment_term_milestone_range do
	json.begin proposal.payment_term_start_milestone
	json.end proposal.payment_term_end_milestone
end

json.payment_mode_milestone_range do
	json.begin proposal.payment_mode_start_milestone
	json.end proposal.payment_mode_end_milestone
end
if proposal.user_id == current_user.id
	user_type = "User"
else
	user_type = "Client"
end
json.type_of_user user_type

json.deposite_versions @deposite do |pVersion|
	unless pVersion.object.empty?
		json.version pVersion.version
		json.modified_by pVersion.user.full_name
		json.old_data pVersion.object
	end
end

json.billing_versions @billing do |bVersion|
	unless bVersion.object.empty?
		json.version bVersion.version
		json.modified_by bVersion.user.full_name
		json.old_data bVersion.object
	end
end

json.other_versions @other do |oVersion|
	unless oVersion.object.empty?
		json.version oVersion.version
		json.modified_by oVersion.user.full_name
		json.old_data oVersion.object
	end
end

json.items proposal.items do |item|
	json.id item.id
	json.name item.name
	json.description item.description
	json.cost_on item.cost_on
	json.cost_on_start_milestone item.cost_on_start_milestone
	json.cost_on_end_milestone item.cost_on_end_milestone
	json.quantity item.quantity
	json.cost_per item.cost_per
	json.itemable_type item.itemable_type
	json.itemable_id item.itemable_id
	json.total_cost item.total_cost
	json.cost_on_milestone_range do
		json.begin item.cost_on_start_milestone
		json.end item.cost_on_end_milestone
	end

	json.versions item.item_versions.order('id Desc') do |iVersion|
		unless iVersion.object.empty?
			json.version iVersion.version
			json.modified_by iVersion.user.full_name
			json.old_data iVersion.object
		end
	end
end

json.pictures proposal.pictures do |picture|
	json.id picture.id
	json.name picture.name
	json.imageable_type picture.imageable_type
	json.imageable_id picture.imageable_id
	json.photo do
		json.name picture.name
		json.url image_url(picture)
	end
	json.manual_link picture.manual_link
	json.created_at picture.created_at
	json.updated_at picture.updated_at
end
