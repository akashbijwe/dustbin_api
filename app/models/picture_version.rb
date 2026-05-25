class PictureVersion < ApplicationRecord
	belongs_to :proposal_version
	belongs_to :picture
	belongs_to :user

	serialize :object, Hash
	serialize :object_changes, Hash
end
