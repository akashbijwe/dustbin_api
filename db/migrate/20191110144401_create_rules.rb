class CreateRules < ActiveRecord::Migration[5.1]
  	def change
    	create_table :rules do |t|
    		t.references :user, index: true
    		t.string :key
    		t.text :text
    		t.text :input_values
    		t.text :selected
    		t.string :input_type
    		t.string :for
      		t.timestamps
    	end
  	end
end
