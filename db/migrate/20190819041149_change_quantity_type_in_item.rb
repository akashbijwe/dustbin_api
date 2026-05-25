class ChangeQuantityTypeInItem < ActiveRecord::Migration[5.1]
  	def change
  		change_column :items, :quantity, :int
  	end
end
