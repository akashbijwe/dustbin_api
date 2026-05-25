class ProposalVersion < ApplicationRecord
	has_many :item_versions
	has_many :picture_versions

	belongs_to :proposal
	belongs_to :user

	serialize :object, Hash
	serialize :object_changes, Hash
end
