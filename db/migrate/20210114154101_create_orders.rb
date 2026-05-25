class CreateOrders < ActiveRecord::Migration[6.0]
  	def change
    	create_table :orders do |t|
    		t.references :user, index: true
    		t.string :ref_num
    		t.decimal :amount, precision: 15, scale: 2, default: 0
    		t.integer :status, index: true
      		t.timestamps
    	end
  	end
end
