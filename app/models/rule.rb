class Rule < ApplicationRecord
	has_many :sub_rules
	belongs_to :user

	accepts_nested_attributes_for :sub_rules, allow_destroy: true, reject_if: :all_blank

	validates :for_class, presence: true

	class << self
		def input_types
			%w(Text Radio Dropdown Checkbox Date)
		end

		def for_class
			%w(Contract)
		end
	end
end
