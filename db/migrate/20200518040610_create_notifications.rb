class CreateNotifications < ActiveRecord::Migration[6.0]
	def change
		create_table :notifications do |t|
			t.integer :note_type, default: 0
			t.string :note_type_id, index: true
			t.integer :status, default: 0
			t.string :actor_id, index: true
			t.string :actor_email, index: true
			t.string :reciepient_id, index: true
			t.string :reciepient_email, index: true
			t.string :action
			t.text :note_text
			t.timestamps
		end
	end
end
