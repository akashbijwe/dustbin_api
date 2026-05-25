class Client < ApplicationRecord
	include PublicActivity::Common
	#searchkick

	belongs_to :user

	has_many :contacts, dependent: :destroy
	accepts_nested_attributes_for :contacts, :allow_destroy => true
	validates_presence_of :contacts

	has_many :proposals, dependent: :destroy
	has_many :invoices, dependent: :destroy
	has_many :contracts, dependent: :destroy

	scope :active_clients, -> { where(deleted: false)}
	scope :inactive_clients, -> { where(deleted: true)}

	amoeba do
		enable
		include_association :contacts
	end

	validates :business_name, presence: true

	extend FriendlyId
	friendly_id :business_name, use: :slugged

	def primary_contact_information
		return self.contacts.where("primary_contact = ?", 'YES').first
	end

	def active?
		return self.deleted == false
	end

	def inactive?
		return self.deleted == true
	end

	def full_address
		addr = ""
		addr += "#{self.address}, " if self.address.present?
		addr += "#{self.city}, " if self.city.present?
		addr += "#{self.pin_code}, " if self.pin_code.present?
		addr += "#{self.state}, " if self.state.present?
		addr += "#{self.country}" if self.country.present?
	end
end
