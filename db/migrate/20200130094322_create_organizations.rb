class CreateOrganizations < ActiveRecord::Migration[6.0]
  	def change
    	create_table :organizations do |t|
    		t.references :user, index: true
    		t.string :name
    		t.text :address
    		t.string :pin_code
    		t.string :city
    		t.string :state
    		t.string :country
    		t.integer :tax_id_type
    		t.string :tax_id_number
      		t.timestamps
    	end
  	end
end
