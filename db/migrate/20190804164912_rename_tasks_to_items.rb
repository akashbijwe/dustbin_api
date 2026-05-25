class RenameTasksToItems < ActiveRecord::Migration[5.1]
  	def change
  		rename_table :tasks, :items
  	end
end
