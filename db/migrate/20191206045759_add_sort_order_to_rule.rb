class AddSortOrderToRule < ActiveRecord::Migration[5.1]
  	def change
  		add_column :rules, :sort_order, :integer
  	end
end
