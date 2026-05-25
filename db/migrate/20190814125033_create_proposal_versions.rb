class CreateProposalVersions < ActiveRecord::Migration[5.1]
	def change
		create_table :proposal_versions do |t|
			t.references :proposal, index: true
			t.text :object
			t.text :object_changes
			t.timestamps
		end
	end
end
