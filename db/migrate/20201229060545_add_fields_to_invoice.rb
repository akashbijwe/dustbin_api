class AddFieldsToInvoice < ActiveRecord::Migration[6.0]
  	def change
  		add_column :invoices, :authorized_emails, :text, array: true, default: []
		add_column :invoices, :sender_id, :bigint, index: true
		add_column :invoices, :tenant_ids, :text, array: true, default: []
  	end
end
