class AddFieldsToTableContractAndPicture < ActiveRecord::Migration[6.0]
  	def change
  		add_reference :contracts, :picture, index: true
  		add_column :pictures, :status, :integer, default: 0
  	end
end
