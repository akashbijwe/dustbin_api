class AddTotalCostToItem < ActiveRecord::Migration[5.1]
	def change
		add_column :items, :total_cost, :decimal, default: 0.0
	end
end
