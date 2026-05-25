class Api::V1::BaseController < ApplicationController
	rescue_from ActiveRecord::RecordNotFound, :with => :render_missing

	rescue_from Apipie::ParamMissing do |e|
		render :json => {status: 'error', code: 422, message: [e.message]}, status: :unprocessable_entity
	end

	rescue_from Apipie::ParamInvalid do |e|
 		render :json => {status: 'error', code: 422, message: [e.message]}, status: :unprocessable_entity
 	end

	resource_description do
		api_version "1"
	end

	# Doorkeeper code
	before_action :doorkeeper_authorize!
	before_action :restrict_access


	def doorkeeper_unauthorized_render_options(error: nil)
		{json: { status: 'error', code: 401, message:[error.description], data:[error]}, status: :unauthorized}
	end

	def render_missing
		render :json => {status: 'error', code: 422, message: ["Invalid Id. Record not found."]}, status: :unprocessable_entity and return
	end

	def shorten_url(url)
		uri = URI.parse(url)
		if Rails.env.development?
			uri.host = ENV['generic_host']
		end
		return Bitly.client.shorten(url)
	end

	private

	def current_user
		if doorkeeper_token
			@current_user ||= User.find(doorkeeper_token.resource_owner_id)
		end
	end

	def restrict_access
		client_id = request.headers['X-Dustbin-Client']
		@doorkeeper_client = Doorkeeper::Application.find_by_uid(client_id)
		render :json => {status: 'error', code: 401, message: ["Un-Authorized access. Please check Client ID with DustBin support Team."]}, status: :unauthorized and return unless @doorkeeper_client
	end
end
