class CreateTasks < ActiveRecord::Migration[5.1]
	def change
		create_table :tasks do |t|
			t.text :name
			t.text :description
			t.string :cost_on
			t.decimal :quantity, default: 0, precision: 15, scale: 2
			t.decimal :cost_per, default: 0, precision: 15, scale: 2
			t.references :proposal, index: true
			t.timestamps
		end
	end
end
