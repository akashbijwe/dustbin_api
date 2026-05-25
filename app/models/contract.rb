class Contract < ApplicationRecord
	include PublicActivity::Common

	has_many :items, as: :itemable, inverse_of: :itemable, dependent: :destroy
	has_many :emails, as: :emailable, inverse_of: :emailable, dependent: :destroy
	has_many :settings, dependent: :destroy
	has_many :e_signs, dependent: :destroy

	belongs_to :sender, class_name: 'User', foreign_key: 'sender_id', optional: true
	belongs_to :user, counter_cache: true
	belongs_to :client
	belongs_to :picture, optional: true
	belongs_to :term, optional: true

	scope :active_contracts, -> { where(deleted: false)}
	scope :inactive_contracts, -> { where(deleted: true)}

	validate :conditional_contract

	after_save :set_total_amount

	enum deposite_type: [:percentage, :rupee]
	enum billing: [:once, :weekly, :monthly, :milestone], _prefix: :billing
	enum status: [:draft, :sent, :approved, :rejected, :negotiate, :inprogress]
	enum reason: [:Price_is_too_high, :Project_completion_time_is_too_much, :Terms_not_agreeable, :other]
	enum current_visited_tab: [:contract, :settings, :review]

	accepts_nested_attributes_for :items, allow_destroy: true
	accepts_nested_attributes_for :settings, allow_destroy: true, reject_if: :all_blank

	extend FriendlyId
	friendly_id :project_name, use: :slugged

	def set_total_amount
		total_amount = self.items.pluck(:total_cost).sum.to_f
		self.update_column(:total_amount, total_amount)
		if Contract.deposite_types.keys.include?(self.deposite_type)
			if self.deposite_type.to_s == "percentage"
				deposite_total_amt = (self.total_amount.to_f/100)*self.deposite_amt
			else
				deposite_total_amt = self.deposite_amt.to_f
			end
			self.update_column(:deposite_total_amt, deposite_total_amt)
		end
	end


	def set_tenant_information(current_user)
		if current_user.id != self.user_id
			tenant_ids = []
			tenant_ids << current_user.id
			self.update_column(:tenant_ids, tenant_ids.uniq)
		end
	end

	def client_sign
		return self.e_signs.client.first
	end

	def contractor_sign
		return self.e_signs.contractor.first
	end

	def last_email
		return self.emails.order("created_at DESC").first
	end

	def mobile_verified?
		if client_sign.present? && contractor_sign.present?
			return client_sign.codes.verified.present? && contractor_sign.codes.verified.present?
		else
			return false
		end
	end

	def can_not_update?
		return [Contract.statuses['sent'], Contract.statuses['approved'], Contract.statuses['rejected']].include?(Contract.statuses[self.status])
	end

	def can_update?
		return [Contract.statuses['draft'], Contract.statuses['negotiate'], Contract.statuses['inprogress']].include?(Contract.statuses[self.status])
	end

	def active?
		return self.deleted == false
	end

	def inactive?
		return self.deleted == true
	end

	def is_object_modfied?
		return !(self.previous_changes.keys - ["updated_at"]).empty?
	end

	def expiration_date
		expiry_setting = self.settings.present? ? self.settings.find_by(key: 'EXPIRATION_DATE') : nil
		if expiry_setting.present? && expiry_setting.value.present?
			date = Time.rfc3339(expiry_setting.value).strftime("%b %d, %Y")
		elsif self.end_date.present?
			date = (self.end_date+1.year).strftime("%b %d, %Y")
		elsif self.start_date.present?
			date = (self.start_date+1.year).strftime("%b %d, %Y")
		end
		return date
	end

	private
	def conditional_contract
		if !project_name.present?
			errors.add(:project_name, "should not be blank.")
		end
		if Contract.statuses[self.status] != Contract.statuses["draft"]
			if !billing.present?
				errors.add(:billing, "should not be blank.")
			end

			if !deposite_required.present?
				errors.add(:deposite_required, "should not be blank.")
			end

			if !deposite_amt.present?
				errors.add(:deposite_amt, "should not be blank.")
			end

			if !deposite_type.present?
				errors.add(:deposite_type, "should not be blank.")
			end
		end
	end
end
