class ESign < ApplicationRecord
	belongs_to :user
	belongs_to :contract, optional: true

	has_one :picture, as: :imageable, inverse_of: :imageable, dependent: :destroy
	accepts_nested_attributes_for :picture, allow_destroy: true
	has_many :codes, as: :codable, inverse_of: :codable, dependent: :destroy

	enum authorized_person_type: [:contractor, :client, :user]
	enum status: [:active, :inactive]

	def verified_otp
		return self.codes.find_by("status = ?", Code.statuses['verified'])
	end

	def default_sign(user, type, authorized_person_type=nil)
		if authorized_person_type.present?
			self.authorized_person_type = authorized_person_type
		end
		self.authorized_person_name = user.full_name
		self.user = user
		self.resource_class = type
		self.sign_date = Time.now
	end
end
