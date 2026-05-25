class AddUserAndVersionIdToVersions < ActiveRecord::Migration[5.1]
	def change
		add_reference :proposal_versions, :user, index: true
		add_reference :item_versions, :user, index: true
		add_reference :picture_versions, :user, index: true

		add_column :proposal_versions, :version, :decimal, default: 0.0
		add_column :item_versions, :version, :decimal, default: 0.0
		add_column :picture_versions, :version, :decimal, default: 0.0
	end
end
