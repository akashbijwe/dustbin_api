class CreateCodes < ActiveRecord::Migration[5.1]
  	def change
    	create_table :codes do |t|
    		t.references :codable, polymorphic: true
    		t.integer :status
    		t.string :otp
    		t.text :message
    		t.string :mobile_number
    		t.string :email
    		t.integer :medium
    		t.decimal :expire_at
    		t.text :gateway_response
      		t.timestamps
    	end
  	end
end
