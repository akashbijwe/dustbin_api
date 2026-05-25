class AddAuthorizedEmailsInProposal < ActiveRecord::Migration[5.1]
  	def change
  		add_column :proposals, :authorized_emails, :text, array: true, default: []
  	end
end
