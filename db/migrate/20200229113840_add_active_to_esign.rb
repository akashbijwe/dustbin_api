class AddActiveToEsign < ActiveRecord::Migration[6.0]
  	def change
  		add_column :e_signs, :status, :integer, default: 0
  	end
end
