class AddDeletedToProposal < ActiveRecord::Migration[5.1]
  	def change
 		add_column :proposals, :deleted,:boolean, default: false
  	end
end
