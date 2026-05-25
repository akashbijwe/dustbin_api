class AddTermsByToContracts < ActiveRecord::Migration[6.0]
  	def change
  		add_column :contracts, :terms_by, :string, default: "dustbin"
  		add_reference :contracts, :term, index: true
  	end
end
