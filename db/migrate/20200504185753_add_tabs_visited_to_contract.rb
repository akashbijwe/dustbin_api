class AddTabsVisitedToContract < ActiveRecord::Migration[6.0]
  	def change
  		add_column :contracts, :current_visited_tab, :integer, default: 0
  	end
end
