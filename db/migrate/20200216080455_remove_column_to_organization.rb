class RemoveColumnToOrganization < ActiveRecord::Migration[6.0]
  	def change
  		remove_column :organizations, :pan_number
  	end
end
