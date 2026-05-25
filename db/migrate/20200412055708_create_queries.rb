class CreateQueries < ActiveRecord::Migration[6.0]
	def change
		create_table :queries do |t|
			t.string :name
			t.string :email
			t.text :message
			t.string :ticket_id, index: true
			t.integer :status, default: 0, index: true
			t.timestamps
		end
	end
end
