class CreateContracts < ActiveRecord::Migration[5.1]
	def change
		create_table :contracts do |t|
			t.references :client, index: true
			t.references :user, index: true
			t.string :project_name
			t.date :start_date
			t.date :end_date
			t.integer :billing
			t.date :billing_start_milestone
			t.date :billing_end_milestone
			t.string :deposite_required
			t.integer :deposite_type
			t.decimal :deposite_amt, default: 0, precision: 15, scale: 2
			t.decimal :deposite_total_amt, default: 0, precision: 15, scale: 2
			t.decimal :total_amount, default: 0, precision: 15, scale: 2
			t.boolean :deleted, default: false
			t.integer :status
			t.string :slug
			t.timestamps
		end
	end
end
