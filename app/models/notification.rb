class Notification < ApplicationRecord
	belongs_to :user, class_name: "User", foreign_key: 'reciepient_id', optional: true

	enum status: [:unread, :read, :trash]
	enum note_type: [:Contract, :Client, :Invoice]
end
