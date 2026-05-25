module ProposalsHelper

	def image_url(picture)
		if picture.photo.metadata.present?
			return picture.photo.metadata['url']
		else
			return picture.photo_url
		end
	end
end
