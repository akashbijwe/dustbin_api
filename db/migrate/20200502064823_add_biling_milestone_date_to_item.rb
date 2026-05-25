class AddBilingMilestoneDateToItem < ActiveRecord::Migration[6.0]
  	def change
  		add_column :items, :billing_start_milestone, :date
  		add_column :items, :billing_end_milestone, :date
  	end
end
