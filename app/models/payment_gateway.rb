class PaymentGateway < ApplicationRecord

	validates :name, presence: true
	validates :status, presence: true

	enum status: {active: '0', in_active: '1'}
end
