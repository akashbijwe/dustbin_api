class CreateSubRules < ActiveRecord::Migration[5.1]
  	def change
    	create_table :sub_rules do |t|
    		t.references :rule, index: true
    		t.string :key
    		t.text :key_types
    		t.string :default_key_type
    		t.text :text
    		t.text :input_values
    		t.text :selected
    		t.string :input_type
      		t.timestamps
    	end
  	end
end
