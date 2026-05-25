class CreatePaymentGateways < ActiveRecord::Migration[6.0]
  	def change
    	create_table :payment_gateways do |t|
    		t.string :name
    		t.string :status
      		t.timestamps
    	end
  	end
end
