class AddIndexToRuleSubRule < ActiveRecord::Migration[6.0]
  	def change
  		add_index :rules, :sort_order
  		add_index :rules, :key
  		add_index :sub_rules, :key
  	end
end
