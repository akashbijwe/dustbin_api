class CreatePayments < ActiveRecord::Migration[6.0]
  	def change
    	create_table :payments do |t|
    		t.references :order, index: true
    		t.references :payment_gateway, index: true
    		t.decimal :amount, precision: 15, scale: 2
    		t.integer :status
    		t.text :gateway_response
      		t.timestamps
    	end
  	end
end
