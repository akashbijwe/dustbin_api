class ChangeCostOnTypeInItem < ActiveRecord::Migration[5.1]
  	def change
  		change_column :items, :cost_on, :integer, using: "cost_on::integer"
 	end
end
