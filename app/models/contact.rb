class Contact < ApplicationRecord
	belongs_to :client

	validates :email, presence: true
	validates :name, presence: true

	validate :check_duplicate_email

	def check_duplicate_email
		if self.client.user.email == self.email
			self.errors.add(:email, "You can not add same email address as your's login")
		end
	end
end
