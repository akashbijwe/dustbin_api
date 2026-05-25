class Item < ApplicationRecord

	belongs_to :itemable, polymorphic: true

	has_many :item_versions
	has_many :taxes, as: :taxable, inverse_of: :taxable, dependent: :destroy

	accepts_nested_attributes_for :taxes, :allow_destroy => true

	enum cost_on: [:fixed_price, :per_hour, :per_week, :per_month, :per_year, :per_item, :milestone, :unit], _prefix: :cost_on

	validates :description, presence: true, if: Proc.new{ |u| !u.itemable.draft?}
	validates :cost_on, presence: true, if: Proc.new{ |u| !u.itemable.draft?}
	validates :quantity, presence: true, if: Proc.new{|u| !u.itemable.draft? && (u.cost_on_per_hour? || u.cost_on_unit?)}
	validates :cost_per, presence: true, if: Proc.new{ |u| !u.itemable.draft?}
	validates :cost_on_start_milestone, presence: true, if: Proc.new{ |u| !u.itemable.draft? && u.cost_on_milestone? }
	validates :cost_on_end_milestone, presence: true, if: Proc.new{ |u| !u.itemable.draft? && u.cost_on_milestone? }

	amoeba do
		enable
		include_association :taxes
	end

	before_save :transform_values

	def transform_values
		self.cost_per = self.cost_per.to_f
		if self.quantity.present? && self.quantity.to_f > 0
			self.cost = self.quantity.to_f * self.cost_per.to_f
		else
			self.cost = self.cost_per.to_f
		end
		self.total_cost = self.cost
	end
end
