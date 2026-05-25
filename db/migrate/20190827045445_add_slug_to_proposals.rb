class AddSlugToProposals < ActiveRecord::Migration[5.1]
	def change
		add_column :proposals, :slug, :string
		add_index :proposals, :slug, unique: true
	end
end
