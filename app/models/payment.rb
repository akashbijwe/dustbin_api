class Payment < ApplicationRecord

	belongs_to :order
	belongs_to :payment_gateway

	enum status: [:inprogress, :success, :failure, :partial]
end
