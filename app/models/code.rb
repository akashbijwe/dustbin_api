class Code < ApplicationRecord

	belongs_to :codable, polymorphic: true

	validates :mobile_number, presence: true
	validates :status, presence: true

	enum status: [:sent, :verified, :rejected, :expired, :wrong_input]
	enum medium: [:mobile, :email]

end
