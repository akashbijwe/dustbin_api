class CreateItemVersions < ActiveRecord::Migration[5.1]
	def change
		create_table :item_versions do |t|
			t.references :proposal_version, index: true
			t.references :item, index: true
			t.text :object
			t.text :object_changes
			t.timestamps
		end
	end
end
