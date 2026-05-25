class Organization < ApplicationRecord
	belongs_to :user

	enum org_type: [:solo, :company]
	enum tax_id_type: [:gst, :pan]
end
