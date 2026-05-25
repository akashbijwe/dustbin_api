class ItemVersion < ApplicationRecord

	belongs_to :proposal_version
	belongs_to :item
	belongs_to :user

	serialize :object, Hash
	serialize :object_changes, Hash
end
