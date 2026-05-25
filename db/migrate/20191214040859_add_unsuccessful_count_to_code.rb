class AddUnsuccessfulCountToCode < ActiveRecord::Migration[5.1]
  	def change
  		add_column :codes, :unsuccessful_count, :decimal, default: 0
  	end
end
