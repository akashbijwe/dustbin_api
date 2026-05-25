class AddItemableToItem < ActiveRecord::Migration[5.1]
  	def up
    	change_table :items do |t|
      		t.references :itemable, polymorphic: true, index: true
      		t.remove_references :proposal, index: true
    	end
  	end

  	def down
    	change_table :items do |t|
      		t.remove_references :itemable, polymorphic: true, index: true
    	end
  	end
end
