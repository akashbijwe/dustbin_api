class Plan < ApplicationRecord

	validates :name, presence: true
	validates :pack_type, presence: true
	validates :expiry_unit, presence: true
	validates :price_unit, presence: true

	enum expiry_unit: {days: '0', month: '1', year: '2'}
	enum name: {beginner: '0', pro: '1'}
	enum pack_type: {free: '0', monthly: '1', quaterly: '2', yearly: '3'}
	enum price_unit: {inr: '0', usd: '1'}

end
