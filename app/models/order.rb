class Order < ApplicationRecord

	belongs_to :user
	has_one :payment
	has_one :plan_subscription

	enum status: [:success, :inprogress, :cancelled]
end
