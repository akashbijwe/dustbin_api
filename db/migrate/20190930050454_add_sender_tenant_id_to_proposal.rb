class AddSenderTenantIdToProposal < ActiveRecord::Migration[5.1]
	def change
		add_column :proposals, :sender_id, :bigint, index: true
		add_column :proposals, :tenant_ids, :text, array: true, default: []
	end
end
