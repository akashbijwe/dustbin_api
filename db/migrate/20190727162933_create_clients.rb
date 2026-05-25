class CreateClients < ActiveRecord::Migration[5.1]
  	def change
    	create_table :clients do |t|
    		t.string :business_name
    		t.text :address
    		t.string :pin_code
    		t.string :city
    		t.string :state
    		t.string :country
    		t.string :tax_id_type
    		t.string :tax_id_number
    		t.references :user, index: true
      		t.timestamps
    	end
  	end
end
