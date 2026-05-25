class PlanSubscription < ApplicationRecord

	belongs_to :user
	belongs_to :plan
	belongs_to :order

	enum status: [:active, :inactive]

end
