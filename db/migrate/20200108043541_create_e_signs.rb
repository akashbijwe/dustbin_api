class CreateESigns < ActiveRecord::Migration[5.1]
  	def change
    	create_table :e_signs do |t|
    		t.references :user, index: true
    		t.references :contract, index: true
    		t.string :created_by_dustbin
    		t.date :sign_date
    		t.string :authorized_person_name
    		t.boolean :authorized_person_type
    		t.string :resource_class
      		t.timestamps
    	end
  	end
end
