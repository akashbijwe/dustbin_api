class CreatePictureVersions < ActiveRecord::Migration[5.1]
	def change
		create_table :picture_versions do |t|
			t.references :proposal_version, index: true
			t.references :picture, index: true
			t.text :object
			t.text :object_changes
			t.timestamps
		end
	end
end
