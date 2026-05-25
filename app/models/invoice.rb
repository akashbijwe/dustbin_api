class Invoice < ApplicationRecord
	include PublicActivity::Common
	
	belongs_to :user
	belongs_to :client

	has_many :items, as: :itemable, inverse_of: :itemable, dependent: :destroy
	has_many :taxes, as: :taxable, inverse_of: :taxable, dependent: :destroy
	has_many :emails, as: :emailable, inverse_of: :emailable, dependent: :destroy

	belongs_to :picture, optional: true

	scope :active, -> { where(deleted: false) }
	scope :inactive, -> { where(deleted: true) }

	accepts_nested_attributes_for :items, :allow_destroy => true
	accepts_nested_attributes_for :taxes, :allow_destroy => true

	amoeba do
		enable
		include_association :items
		include_association :taxes
	end

	validates_presence_of :items

	before_create :transform_values
	before_update :transform_values

	after_save :set_tax_and_discount_amount
	after_create :generate_invoice_num

	enum discount_type: [:percentage, :rupee]
	enum status: [:inprogress, :draft, :sent]
	enum current_visited_tab: [:invoice, :review]

	extend FriendlyId
	friendly_id :name, use: :slugged

	def transform_values
		#plain amount excluding taxes and discount
		self.amount = self.items.pluck(:cost).sum.to_f
	end

	def set_tax_and_discount_amount
		total_amount = self.items.pluck(:cost).sum.to_f
		total_discount_amt = 0
		total_tax_amount = 0

		if Invoice.discount_types.keys.include?(self.discount_type) && discount_amt.to_f > 0
			if self.percentage?
				total_discount_amt = (total_amount.to_f/100)*self.discount_amt.to_f
			else
				total_discount_amt = self.discount_amt.to_f
			end
			total_amount = total_amount - total_discount_amt
		end

		#tax on total invoice
		if self.taxes.present?
			self.taxes.each do |tax|
				if tax.percentage?
					tax_amount = (total_amount.to_f/100)*tax.tax_amt.to_f
				else
					tax_amount = tax.tax_amt.to_f
				end
				tax.update_column(:amount, tax_amount)
			end
			total_tax_amount = self.taxes.pluck(:amount).sum.to_f

			total_amount = total_amount + total_tax_amount
		end

		#tax per item code
		self.items.each do |item|
			total_item_tax_amount = 0
			if item.taxes.present?				
				item_amount = item.cost.to_f
				item.taxes.each do |tax|
					if Tax.tax_types.keys.include?(tax.tax_type) && tax.tax_amt > 0
						if tax.percentage?
							total_tax_amt = (item_amount.to_f/100)*tax.tax_amt.to_f
						else
							total_tax_amt = tax.tax_amt.to_f
						end
						tax.update(amount: total_tax_amt)
					end
				end
				total_item_tax_amount = item.taxes.pluck(:amount).sum.to_f
			end
			total_cost = item.cost + total_item_tax_amount
			item.update(total_tax_amount: total_item_tax_amount, total_cost: total_cost)
		end
		total_item_tax_amount = self.items.pluck(:total_tax_amount).sum.to_f
		total_tax_amount = total_tax_amount + total_item_tax_amount
		
		total_amount = total_amount + total_item_tax_amount
		
		#total_amountincludes taxes and discount.
		#total_discount_amt include plain discount on total invoice
		#total_tax_amount include all taxes total. including invoice tax/each item tax. one at the time
		self.update_columns(total_amount: total_amount, total_discount_amt: total_discount_amt, total_tax_amount: total_tax_amount)
	end

	def generate_invoice_num
		num = (Time.now.strftime("%M%S")+self.id.to_s+self.user_id.to_s+self.client_id.to_s+Time.now.strftime("%d%m"))[0..9]
		self.update_column(:invoice_num, num)
	end

	def set_invoice_name
		return "INVOICE-#{self.client_id.to_s}-#{self.user_id.to_s}-#{(0...6).map { (65 + rand(26)).chr }.join}"
	end

	def logo_url
		url = ''
		logo = self.picture
		if logo.present? && logo.name == "LOGO"
			url = logo.photo_url
		end
		return url
	end

	#include all item cost includig items taxes.
	def sub_total
		self.items.pluck(:total_cost).sum.to_f
	end

	def find_tax_level
		level = "no_tax"
		if self.taxes.present?
			return "invoice"
		end
		self.items.each do |item|
			if item.taxes.present?
				level = "item"
				break
			end
		end
		return level
	end
end
