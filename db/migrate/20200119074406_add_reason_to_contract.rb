class AddReasonToContract < ActiveRecord::Migration[6.0]
  	def change
  		add_column :contracts, :reason, :integer
  		add_column :contracts, :reason_details, :string
  	end
end
