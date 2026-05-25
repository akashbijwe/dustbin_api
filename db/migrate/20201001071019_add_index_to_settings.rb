class AddIndexToSettings < ActiveRecord::Migration[6.0]
  	
  	def change
  		add_index :settings, :key
  		add_index :settings, :value
  		add_index :settings, :key1
  		add_index :settings, :value1
  		add_index :settings, :key2
  		add_index :settings, :value2
  		add_index :settings, :key3
  		add_index :settings, :value3
  		add_index :settings, :key4
  		add_index :settings, :value4
  		add_index :settings, :key5
  		add_index :settings, :value5

  	end
end
