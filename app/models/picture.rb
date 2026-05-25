class Picture < ApplicationRecord

	has_many :picture_versions

	belongs_to :imageable, polymorphic: true

	mount_base64_uploader :photo, ImageUploader

	before_destroy :remove_cloudinary_image

	scope :logo,  -> {where(name: 'LOGO')}
	scope :profile, -> {where(name: 'PROFILE')}

	enum status: [:active, :inactive]

	def remove_cloudinary_image
		if self.photo.present? && self.photo.file.exists?
			self.photo.file.delete
		end
	end

end
