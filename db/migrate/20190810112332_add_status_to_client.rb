class AddStatusToClient < ActiveRecord::Migration[5.1]
	def change
		add_column :clients, :deleted, :boolean, default: false
	end
end
