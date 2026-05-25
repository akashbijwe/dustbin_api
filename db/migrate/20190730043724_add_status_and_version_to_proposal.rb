class AddStatusAndVersionToProposal < ActiveRecord::Migration[5.1]
	def change
		add_column :proposals, :status, :string
		add_column :proposals, :version, :decimal, precision: 15, scale: 5
	end
end
