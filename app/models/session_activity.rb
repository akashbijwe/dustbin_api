class SessionActivity < ApplicationRecord
	belongs_to :user

	serialize :ip_response, Hash
end
