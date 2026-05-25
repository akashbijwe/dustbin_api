class CreatePlans < ActiveRecord::Migration[6.0]
  	def change
    	create_table :plans do |t|
    		t.string :name
    		t.string :pack_type
    		t.string :price_unit
    		t.integer :price
    		t.string :contract_count
    		t.string :expiry
    		t.string :expiry_unit
      		t.timestamps
    	end
  	end
end
