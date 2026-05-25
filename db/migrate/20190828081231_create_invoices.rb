class CreateInvoices < ActiveRecord::Migration[5.1]
  	def change
    	create_table :invoices do |t|
    		t.references :user, index: true
    		t.references :client, inde: true
    		t.boolean :deleted, default: false
    		t.string :slug
      		t.timestamps
    	end
  	end
end
