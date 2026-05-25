class CreateTaxes < ActiveRecord::Migration[6.0]
  	def change
    	create_table :taxes do |t|
    		
    		t.integer :name
    		t.decimal :percentage, default: 0, precision: 15, scale: 2
    		t.decimal :amount, default: 0, precision: 15, scale: 2
    		t.references :invoice, index: true

      		t.timestamps
    	end
  	end
end
