class CreateTerms < ActiveRecord::Migration[6.0]
	def change
		create_table :terms do |t|
			t.references :user, index: true
			t.text :data_html
			t.integer :status, default: 0
			t.timestamps
		end
	end
end
