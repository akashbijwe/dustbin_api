class CreateProposals < ActiveRecord::Migration[5.1]
	def change
		create_table :proposals do |t|
			t.string :name
			t.text :description
			t.date :start_date
			t.date :end_date
			t.string :payment_mode
			t.string :payment_term
			t.string :deposite_required
			t.decimal :deposite_amt, default: 0, precision: 15, scale: 2
			t.references :client, index: true
			t.timestamps
		end
	end
end
