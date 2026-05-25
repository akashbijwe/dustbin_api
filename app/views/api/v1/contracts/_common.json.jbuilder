json.id contract.id
json.project_name contract.project_name
json.start_date contract.start_date
json.end_date contract.end_date
json.billing contract.billing
json.billing_start_milestone contract.billing_start_milestone
json.billing_end_milestone contract.billing_end_milestone
json.deposite_required contract.deposite_required
json.deposite_amt contract.deposite_amt
json.deposite_type contract.deposite_type
json.deposite_total_amt contract.deposite_total_amt
json.client_id contract.client_id
json.client_slug contract.client.slug
json.status contract.status
json.created_at contract.created_at
json.slug contract.slug
json.total_amount contract.total_amount
json.deleted contract.deleted
json.remote_ip contract.remote_ip

json.billing_milestone_range do
	json.begin contract.billing_start_milestone
	json.end contract.billing_end_milestone
end

json.items contract.items.order('id asc') do |item|
	json.id item.id
	json.description item.description
	json.quantity item.quantity
	json.cost_on item.cost_on
	json.cost_per item.cost_per
	json.itemable_type item.itemable_type
	json.itemable_id item.itemable_id
	json.total_cost item.total_cost
	json.billing_start_milestone item.billing_start_milestone
	json.billing_end_milestone item.billing_end_milestone
end