class AddDeletedFromToClientContract < ActiveRecord::Migration[6.0]
  	def change
  		add_column :clients, :deleted_from, :string
  		add_column :contracts, :deleted_from, :string
  		add_column :proposals, :deleted_from, :string
  		add_column :invoices, :deleted_from, :string
  	end
end
