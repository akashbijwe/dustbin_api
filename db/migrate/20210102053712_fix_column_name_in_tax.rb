class FixColumnNameInTax < ActiveRecord::Migration[6.0]
  	def change
  		rename_column :taxes, :percentage, :tax_type
  		change_column :taxes, :tax_type , :int , default: 0
  		add_column :taxes, :tax_amt, :decimal, precision: 15, scale: 2, default: 0 
  	end
end
