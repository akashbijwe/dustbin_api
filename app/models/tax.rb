class Tax < ApplicationRecord

	#belongs_to :invoice
	belongs_to :taxable, polymorphic: true

	enum name: [:gst, :cgst, :sgst, :igst]
	enum tax_type: [:percentage, :rupee]

	validates :name, presence: true
	validates :amount, presence: true

end
