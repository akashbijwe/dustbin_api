class User < ApplicationRecord
	include PublicActivity::Common
	# Include default devise modules. Others available are:
	# :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
	devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable, :omniauthable, :async, :confirmable, omniauth_providers: [:google_oauth2, :facebook]

	has_many :access_tokens, class_name:  "Doorkeeper::AccessToken", foreign_key: :resource_owner_id, dependent: :delete_all
	has_many :oauth_applications, class_name: 'Doorkeeper::Application', as: :owner, dependent: :delete_all
	has_many :clients
	has_many :proposals
	has_many :invoices
	has_many :contracts
	has_many :e_signs
	has_many :pictures, as: :imageable, inverse_of: :imageable, dependent: :destroy
	has_many :session_activities
	has_many :codes, as: :codable, inverse_of: :codable, dependent: :destroy
	has_many :posts
	has_many :terms
	has_many :notifications, class_name: 'Notification', foreign_key: 'reciepient_id'
	has_many :plan_subscriptions
	has_many :orders

	has_one :organization

	accepts_nested_attributes_for :pictures, allow_destroy: true, reject_if: proc { |u| u[:name].blank? || u[:photo].blank? }
	accepts_nested_attributes_for :organization, allow_destroy: true
	accepts_nested_attributes_for :terms, allow_destroy: true, reject_if: proc {|u| u[:data_html].blank?}

	enum user_type: [:user,:client]

	#admin model
	has_many :rules

	# validates :contact_num, uniqueness: true

	extend FriendlyId
	friendly_id :first_name, use: :slugged

	after_create :send_welcome_message

	class << self
		def authenticate(email, password)
			user = User.find_for_authentication(email: email)
			user.try(:valid_password?, password) ? user : nil
		end

		def from_omniauth(auth)
			where(provider: auth.provider, uid: auth.uid).first_or_create do |user|
				user.email = auth.info.email
				user.provider = auth.provider
				user.uid = auth.uid
				user.password = Devise.friendly_token[0,20]
				user.first_name = auth.info.first_name
				user.last_name = auth.info.last_name
				user.token = auth.credentials.token
				user.expires = auth.credentials.expires
				user.expires_at = auth.credentials.expires_at
				user.refresh_token = auth.credentials.refresh_token
				user.skip_confirmation! unless user.confirmed?
			end
		end

		def associated_has_many_models_hash_for_trash
			return {client: ['contract', 'invoice']}
		end

		def associated_has_one_models_hash_for_trash
			return {contract: ['client'], invoice: ['client']}
		end
	end

	def reset_password_token!
		raw, enc = Devise.token_generator.generate(self.class, :reset_password_token)
		self.reset_password_token   = enc
		self.reset_password_sent_at = Time.now.utc
		self.save(validate: false)
		raw
	end

	def admin?
		return self.role == "admin"
	end

	def full_name
		return (self.first_name.to_s+" "+self.last_name.to_s).strip
	end

	def is_mobile_verified?
		return self.verified.to_s.split(",").include?('MOBILE')
	end

	def is_email_verified?
		return self.confirmed?
	end

	def send_email_confirmation
		raw, enc = Devise.token_generator.generate(self.class, :confirmation_token)
		token  = raw
		self.confirmation_token   = enc
		self.confirmation_sent_at = Time.now.utc
		self.save
		MailerWorker.perform_async({type: 'resend_confirmation', user_id: self.id, token: token})
	end

	def profile_completed?
		solo = first_name.present? && email.present? && contact_num.present? && organization.present? && organization.pin_code.present? && organization.city.present? && organization.state.present? && organization.country.present? && organization.tax_id_number.present?
		if organization.present? && Organization.org_types[organization.org_type] == Organization.org_types['solo']
			return solo
		else
			company = organization.present? && organization.name.present? && organization.address.present?
			return solo && company
		end
	end

	def confirmed!
		User.confirm_by_token(self.confirmation_token)
	end

	def set_admin!
		self.role = "admin"
		self.save!
	end

	def remove_admin!
		self.role = ""
		self.save!
	end

	def user_logo
		return self.pictures.active.logo.first
	end

	def send_welcome_message
		MailerWorker.perform_async({type: 'Welcome_email', user_id: self.id})
	end

	def full_address
		addr = ""
		if organization.present?
			addr += "#{organization.address}, " if organization.address.present?
			addr += "#{organization.city}, " if organization.city.present?
			addr += "#{organization.state}, " if organization.state.present?
			addr += "#{organization.country}, " if organization.country.present?
			addr += "#{organization.pin_code}" if organization.pin_code.present?
		end
		return addr
	end

	def active_plan
		self.plan_subscriptions.active.first
	end

	def activate_beginner_plan!
		PlanSubscriptionWorker.perform_async({type: 'ManualPlanActivation', current_user_id: self.id})
	end
end
