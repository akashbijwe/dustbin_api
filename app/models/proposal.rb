class Proposal < ApplicationRecord

	has_many :items, as: :itemable, inverse_of: :itemable, dependent: :destroy
	has_many :pictures, as: :imageable, inverse_of: :imageable, dependent: :destroy
	has_many :proposal_versions, dependent: :destroy

	belongs_to :client
	belongs_to :user
	belongs_to :sender, class_name: 'User', foreign_key: 'sender_id', optional: true

	scope :active_proposals, -> { where(deleted: false) }
	scope :inactive_proposals, -> { where(deleted: true) }

	enum status: [:draft, :sent, :approved, :rejected, :negotiate]
	enum payment_mode: [:once, :weekly, :monthly, :milestone], _prefix: :payment_mode
	enum payment_term: [:within_7_days, :within_30_days, :milestone], _prefix: :payment_term

	accepts_nested_attributes_for :items, allow_destroy: true
	accepts_nested_attributes_for :pictures, allow_destroy: true, reject_if: proc { |u| u[:manual_link].blank? && u[:photo].blank? }

	before_create :set_status_version
	after_save :set_proposal_total_amount
	#after_save :create_project, if: Proc.new { |u| u.approved? }

	amoeba do
		enable
		include_association :items
		include_association :pictures
	end

	validates_presence_of :items
	validates :name, presence: true
	validates :payment_mode, presence: true
	validates :deposite_required, presence: true
	validates :deposite_amt, presence: true, if: Proc.new{ |u| u.deposite_required == "true" }
	validates :payment_mode_start_milestone, presence: true, if: Proc.new{ |u| u.payment_mode_milestone? }
	validates :payment_mode_end_milestone, presence: true, if: Proc.new{ |u| u.payment_mode_milestone? }
	validates :payment_term_start_milestone, presence: true, if: Proc.new{ |u| u.payment_term_milestone? }
	validates :payment_term_end_milestone, presence: true, if: Proc.new{ |u| u.payment_term_milestone? }

	extend FriendlyId
	friendly_id :name, use: :slugged

	def set_status_version
		self.version = 1.0
		self.status = Proposal.statuses[:draft]
	end

	def log_version(user_id)
		if self.negotiate?
			VersionLogs.new(self, user_id).process
		end
	end

	def create_project
		ProjectService.new(self).process
	end

	def set_proposal_total_amount
		total_amount = self.items.pluck(:total_cost).sum.to_f
		self.update_column(:total_amount, total_amount)
	end

	def set_tenant_information(current_user)
		if current_user.id != self.user_id
			tenant_ids = []
			tenant_ids << current_user.id
			self.update_column(:tenant_ids, tenant_ids.uniq)
		end
	end
end
