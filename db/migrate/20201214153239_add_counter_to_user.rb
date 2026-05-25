class AddCounterToUser < ActiveRecord::Migration[6.0]
	def change
		add_column :users, :contracts_count, :integer
		
		User.all.pluck(:id).each do |id|
			User.reset_counters(id, :contracts_count)
		end
	end
end
