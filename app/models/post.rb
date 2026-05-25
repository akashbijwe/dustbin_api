class Post < ApplicationRecord
	belongs_to :user, optional: true
	belongs_to :query

	validates :body, presence: true
end
