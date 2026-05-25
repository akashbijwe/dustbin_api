class Query < ApplicationRecord
	has_many :posts

	enum status: [:open, :close, :rejected]
end
