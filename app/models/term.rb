class Term < ApplicationRecord
	
	enum status: [:active, :inactive]

	validates :data_html, presence: true
end
