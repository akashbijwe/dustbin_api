class RemoveMilestoneDateToItem < ActiveRecord::Migration[5.1]
  	def change
  		remove_column :items, :milestone_date
  	end
end
