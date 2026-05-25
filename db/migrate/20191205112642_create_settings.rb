class CreateSettings < ActiveRecord::Migration[5.1]
  	def change
    	create_table :settings do |t|
    		t.references :contract
    		t.string :key
    		t.string :key_types
    		t.string :default_key_type
    		t.text :text
    		t.string :value
    		t.string :input_type
    		t.string :key1
    		t.string :key1_types1
    		t.string :default_key_type1
    		t.text :text1
    		t.string :value1
    		t.string :input_type1
    		t.string :key2
    		t.string :key2_types2
    		t.string :default_key_type2
    		t.text :text2
    		t.string :value2
    		t.string :input_type2
    		t.string :key3
    		t.string :key3_types3
    		t.string :default_key_type3
    		t.text :text3
    		t.string :value3
    		t.string :input_type3
    		t.string :key4
    		t.string :key4_types4
    		t.string :default_key_type4
    		t.text :text4
    		t.string :value4
    		t.string :input_type4
    		t.string :key5
    		t.string :key5_types5
    		t.string :default_key_type5
    		t.text :text5
    		t.string :value5
    		t.string :input_type5
      		t.timestamps
    	end
  	end
end
