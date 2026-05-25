class RenameForInRule < ActiveRecord::Migration[5.1]
  	def change
  		rename_column :rules, :for, :for_class
  	end
end
