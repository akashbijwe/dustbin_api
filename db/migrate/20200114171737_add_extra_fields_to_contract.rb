class AddExtraFieldsToContract < ActiveRecord::Migration[6.0]
	def change
		add_column :contracts, :authorized_emails, :text, array: true, default: []
		add_column :contracts, :sender_id, :bigint, index: true
		add_column :contracts, :tenant_ids, :text, array: true, default: []
	end
end
