class Api::V1::NonAuthsController < ApplicationController
	respond_to :json

	rescue_from ActiveRecord::RecordNotFound, :with => :render_missing
	before_action :restrict_access

	before_action :current_client, only: [:proposal_details, :contract_details]
	before_action :current_proposal, only: [:proposal_details]
	before_action :current_contract, only: [:contract_details]
	before_action :current_user, only: [:contract_details]

	rescue_from Apipie::ParamMissing do |e|
		render :json => {status: 'error', code: 422, message: [e.message]}, status: :unprocessable_entity
	end

	rescue_from Apipie::ParamInvalid do |e|
		render :json => {status: 'error', code: 422, message: [e.message]}, status: :unprocessable_entity
	end

	resource_description do
		api_version "1"
	end

	resource_description do
		short 'Dustbin Non Auth Proposal api'
		formats ['json']

		error 401, "Unauthorized"
		error 403, "Forbidden"
		error 404, "Not Found - The server has not found anything matching the Request-URI"
		error 422, "Unprocessable Identity"
		error 500, "Server crashed for some reason."
		error 204, "No Content"
		description <<-EOS
			== API Endpoint

			The API Endpoint is:
			http://localhost:3000/api/v1/non_auths/proposal_details

			== API Version

			Dustbin users can access various versions of API by passing the Version number in the API Endpoint.
			Please Note, Currently the only available version is v1.

			== API Client Id

			Api are available to only listed clients. clients have to pass their client id in the header to access any api.
			Example: curl http://localhost:3000/api/v1/non_auths/proposal_details -H 'X-Dustbin-Client: XXXX XXXX XXXX XXXX'
		EOS
	end

	api :GET, "/v1/non_auths/proposal_details", "Api to get proposal details in Non auth way"
	api_version "1"
	description "Dustbin proposals Api.
	Authentication not required.
	Client id required.
	Request Type :: GET"
	param :client_id, String, desc: "Client id", required: true
	param :proposal_id, String, desc: "Contract id", required: true
	meta extra_info: {visible: true}
	def proposal_details

	end

	api :GET, "/v1/non_auths/contract_details", "Api to get contract details in Non auth way"
	api_version "1"
	description "Dustbin contract Api.
	Authentication not required.
	Client id required.
	Request Type :: GET"
	param :client_id, String, desc: "Client id", required: true
	param :contract_id, String, desc: "Contract id", required: true
	meta extra_info: {visible: true}
	def contract_details
		@modification_access = nil
		current_user_id = nil
		if current_user.present?
			@modification_access = @contract.client.contacts.where("primary_contact = ? and email = ?", "YES", current_user.email).first
		end

		if current_user.present?
			current_user_id = current_user.id
		end
		
		NotificationWorker.perform_async({note_type_id: @contract.id, current_user: current_user_id, note_type: 'Contract', action: 'view'})
	end

	api :POST, "/v1/non_auths/contact_us", "Api to contact us"
	api_version "1"
	description "Dustbin contact us API.
	Authentication not required.
	Client id required.
	Request Type :: POST"
	param :query, Hash, :desc => "Contact us details", required: true do
		param :name, String, desc: "Name", required: true
		param :email, String, desc: "E-Mail", required: true
		param :message, String, desc: "Message", required: true
	end
	meta extra_info: {visible: true}
	def contact_us
		query = Query.new(query_params)
		query.ticket_id = SecureRandom.alphanumeric.upcase
		if query.save
			MailerWorker.perform_async({type: 'notify_admin_query', query_id: query.id})
			render json: {status: "success", code: 200, message: ["Query submitted successfully"], data: []}
		else
			render json: {status: "error", code: 422, message: ["Something went wrong"], data: []}
		end
	end

	api :GET, "/v1/non_auths/plans", "Api to get Plans"
	api_version "1"
	description "Dustbin Plans API.
	Authentication not required.
	Client id required.
	Request Type :: GET"
	def plans
		
	end

	api :GET, "/v1/non_auths/get_invoice", "Api to get invoice"
	api_version "1"
	description "Dustbin Plans API.
	Authentication not required.
	Client id required.
	Request Type :: GET"
	param :id, String, desc: "invoice slug", required: true
	def get_invoice
		@invoice = Invoice.active.includes(:items, :taxes, :client, :user).friendly.find(params[:id])
	end



	private
	def current_client
		@client = Client.active_clients.includes(:contacts).friendly.find(params[:client_id])
		unless @client.present?
			render json: {status: 'error', code: 422, message: 'Client not found', data: []}, status: :unprocessable_entity
		end
	end

	def current_proposal
		@proposal = @client.proposals.active_proposals.includes(:items, :pictures).friendly.find(params[:proposal_id])
		unless @proposal.present?
			render json: {status: 'error', code: 422, message: ['Proposal not found'], data: []}, status: :unprocessable_entity
		end
	end

	def current_contract
		@contract = @client.contracts.active_contracts.includes(:items, :e_signs, :client).friendly.find(params[:contract_id])
		unless @contract.present?
			render json: {status: 'error', code: 422, message: ['Contract not found'], data: []}, status: :unprocessable_entity
		end
	end

	def restrict_access
		client_id = request.headers['X-Dustbin-Client']
		@client = Doorkeeper::Application.find_by_uid(client_id)
		render :json => {status: 'error', code: 401, message: ["Un-Authorized access. Please check Client ID with DustBin support Team."]}, status: :unauthorized and return unless @client
	end

	def render_missing
		render :json => {status: 'error', code: 422, message: ["Invalid Id. Record not found."]}, status: :unprocessable_entity and return
	end

	def current_user
		if doorkeeper_token
			@current_user ||= User.find(doorkeeper_token.resource_owner_id)
		end
	end

	def query_params
		params.require(:query).permit(:name, :email, :message)
	end
end
