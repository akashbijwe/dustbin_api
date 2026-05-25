class Api::V1::ProposalsController < Api::V1::BaseController
	respond_to :json

	before_action :current_client, only: [:index, :create, :new, :update, :edit, :send_proposal, :versions, :destroy, :dup_proposal, :show]
	before_action :current_proposal, only: [:update, :edit, :send_proposal, :versions, :destroy, :dup_proposal,:show]
	before_action :set_pagination, only: [:index, :versions, :user_proposals]

	resource_description do
		short 'Dustbin Proposal api'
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
			http://localhost:3000/api/v1/proposals

			== API Version

			Dustbin users can access various versions of API by passing the Version number in the API Endpoint.
			Please Note, Currently the only available version is v1.

			== API Client Id

			Api are available to only listed clients. clients have to pass their client id in the header to access any api.
			Example: curl http://localhost:3000/api/v1/proposals -H 'X-Dustbin-Client: XXXX XXXX XXXX XXXX'

			== API Authentication

			Some of the actions are users generated and require a valid access token to be passed in the header.
			Dustbin uses OAUTH2 standards to authenticate a users credential. Pass the valid access token in the header to perform these action.
			Example: curl http://localhost:3000/api/v1/proposals -H ''
			Valid Client Id is also required along with this.
		EOS
	end

	api :GET, "/v1/clients/:client_id/proposals", "Api to get current logged in users client proposal."
	api_version "1"
	description "Dustbin proposals Api.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :client_id, String, :desc => "Client id", :required => true
	meta extra_info: {visible: true}
	def index
		@proposals = @client.proposals.includes(:items, :pictures).order("updated_at DESC").paginate(page: @current_page, per_page: @per_page)
		@total_pages = (@proposals.count / @per_page.to_f).ceil
	end

	api :GET, "/v1/clients/:client_id/proposals/new", "Api to init current logged in users client proposal."
	api_version "1"
	description "Dustbin proposals Api.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :client_id, String, :desc => "Client id", :required => true
	meta extra_info: {visible: true}
	def new
		@proposal = @client.proposals.new
		@item = @proposal.items.new
		@picture = @proposal.pictures.new
	end

	api :POST, "/v1/clients/:client_id/proposals", "Api to create current logged in users client proposal."
	api_version "1"
	description "Dustbin proposals Api.
	Authentication required.
	Client id required.
	Request Type :: POST"
	param :client_id, String, :desc => "Client id", :required => true
	param :proposal, Hash, :desc => "Proposal info" do
		param :name, String, :desc => "Name of Proposal", :required => true
		param :description, String, :desc => "Description of Proposal", :required => false
		param :start_date, String, :desc => "Start date of billing", :required => false
		param :end_date, String, :desc => "End date of billing", :required => false
		param :payment_mode, String, :desc => "Payment mode of billing", :required => true
		param :payment_mode_start_milestone, String, desc: "if payment mode is selected as milestone", required: false
		param :payment_mode_end_milestone, String, desc: "if payment mode is selected as milestone", required: false
		param :payment_term, String, :desc => "Payment term of billing", :required => true
		param :payment_term_start_milestone, String, desc: "if payment term is selected as milestone", required: false
		param :payment_term_end_milestone, String, desc: "if payment term is selected as milestone", required: false
		param :deposite_required, String, :desc => "Deposite required for proposal", :required => true
		param :deposite_amt, String, :desc => "Deposite amount for proposal", :required => false
		param :status, String, :desc => "Status of proposal", :required => false
		param :version, Float, :desc => "current version of proposal", :required => false
		param :items_attributes, Array, :desc => "items info" do
			param :name, String, :desc => "name of task", required: true
			param :cost_on, String, :desc => "cost on period", required: true
			param :quantity, Integer, :desc => "quantity in period", required: true
			param :cost_per, String, :desc => "cost per quantity period", required: true
			param :cost_on_start_milestone, String, desc: "if cost on is selected as milestone", required: false
			param :cost_on_end_milestone, String, desc: "if cost on is selected as milestone", required: false
			param :itemable_type, String, desc: "From which class the item", required: false
			param :itemable_id, Integer, desc: "Primary key of temable class", required: false
		end
		param :pictures_attributes, Array, :desc => "pictures info" do
			param :name, String, desc: "Name of picture", required: false
			param :imageable_type, String, desc: "From which class the image", required: false
			param :imageable_id, Integer, desc: "Primary key of imageable class", required: false
			#param :photo, ActionDispatch::Http::UploadedFile, desc: "photo details", required: false
			param :manual_link, String, desc: "Manual photo link", required: false
		end
	end
	meta extra_info: {visible: true}
	def create
		@proposal = @client.proposals.build(proposal_params)
		@proposal.user = current_user
		@proposal.save
	end

	api :GET, "/v1/clients/:client_id/proposals/:id", "Api to show Proposal"
	api_version "1"
	description "Dustbin show proposal Api.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :client_id, String, :desc => "Client id", :required => true
	param :id, String, desc: "Proposal id", required: true
	meta extra_info: {visible: true}
	def show

	end

	api :GET, "/v1/clients/:client_id/proposals/:id/edit", "Api to edit init current logged in users client proposal."
	api_version "1"
	description "Dustbin proposals Api.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :client_id, String, :desc => "Client id", :required => true
	param :id, String, desc: "Proposal id", required: true
	meta extra_info: {visible: true}
	def edit

	end

	api :PUT, "/v1/clients/:client_id/proposals/:id", "Api to update current logged in users client proposal."
	api_version "1"
	description "Dustbin proposals Api.
	Authentication required.
	Client id required.
	Request Type :: PUT"
	param :client_id, String, :desc => "Client id", :required => true
	param :id, String,desc: "proposal primary key", required: true
	param :proposal, Hash, :desc => "Proposal info" do
		param :name, String, :desc => "Name of Proposal", :required => true
		param :description, String, :desc => "Description of Proposal", :required => false
		param :start_date, String, :desc => "Start date of billing", :required => false
		param :end_date, String, :desc => "End date of billing", :required => false
		param :payment_mode, String, :desc => "Payment mode of billing", :required => true
		param :payment_term, String, :desc => "Payment term of billing", :required => true
		param :deposite_required, String, :desc => "Deposite required for proposal", :required => true
		param :deposite_amt, String, :desc => "Deposite amount for proposal", :required => false
		param :status, String, :desc => "Status of proposal", :required => true

		param :items_attributes, Array, :desc => "client contact info" do
			param :id, Integer, desc: "primary key of item", required: false
			param :name, String, :desc => "name of task", required: true
			param :cost_on, String, :desc => "cost on period", required: true
			param :quantity, Integer, :desc => "quantity in period", required: true
			param :cost_per, String, :desc => "cost per quantity period", required: true
			param :itemable_type, String, desc: "From which class the item", required: false
			param :itemable_id, Integer, desc: "Primary key of temable class", required: false
		end
		param :pictures_attributes, Array, :desc => "client contact info" do
			param :id, Integer, desc: "primary key of picture", required: false
			param :name, String, desc: "Name of picture", required: false
			param :imageable_type, String, desc: "From which class the image", required: false
			param :imageable_id, Integer, desc: "Primary key of imageable class", required: false
			#param :photo, ActionDispatch::Http::UploadedFile, desc: "photo details", required: false
			param :manual_link, String, desc: "Manual photo link", required: false
		end
	end
	meta extra_info: {visible: true}
	def update
		@proposal.update(proposal_params)
	end

	api :DELETE, "/v1/clients/:client_id/proposals/:id", "Api for soft delete proposal."
	api_version "1"
	description "Dustbin current logged in user client proposal delete.
	Authentication required.
	Client id required.
	Request Type :: DELETE"
	param :client_id, String, desc: "Client Id", required: true
	param :id, String, desc: "Proposal Id", required: true
	meta extra_info: {visible: true}
	def destroy
		if @proposal.update(deleted: true)
			render json: {status: 'success', code: 200, message: "Proposal moved in Trash", data: [@proposal]}
		else
			render json: {status: 'error', code: 422, message: [@client.errors.messages], data: []}
		end
	end

	api :POST, "/v1/clients/:client_id/proposals/:id/send_proposal", "Api to send proposal to client by email."
	api_version "1"
	description "Dustbin send proposal Api.
	Authentication required.
	Client id required.
	Request Type :: POST"
	param :client_id, String, :desc => "Client id", :required => true
	param :id, String, desc: "Proposal id", required: true
	param :email, Hash, :desc => "Proposal email to client contacts" do
		param :ids, Array, desc: "Client contact ids", required: true
		param :subject, String, desc: "Subject for email", required: true
		param :body, String, desc: "Email body", required: true
	end
	meta extra_info: {visible: true}
	def send_proposal
		begin
			email = {contact_ids: params[:email][:ids], subject: params[:email][:subject], body: params[:email][:body]}
			MailerWorker.perform_async({user_id: current_user.id, client_id: @client.id, object_id: @proposal.id, type: 'send_proposal', email: email})
			render json: {status: "success", code: 200, message: "Proposal send successfully.", data: []}
		rescue Exception => e
			render json: {status: "error", code: 500, message: e.message, data: []}, status: :unprocessable_entity
		end
	end

	api :GET, "/v1/clients/:client_id/proposals/:id/versions_history", "Api to fetch proposal modification history."
	api_version "1"
	description "Dustbin proposal version Api.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :client_id, String, :desc => "Client id", :required => true
	param :id, String, desc: "Proposal id", required: true
	meta extra_info: {visible: true}
	def versions
		@versions = @proposal.proposal_versions.includes(:item_versions, :picture_versions).order("id ASC").paginate(page: @current_page, per_page: @per_page)
		@total_pages = (@versions.count / @per_page.to_f).ceil
	end

	api :GET, "/v1/proposals/user_proposals", "Api to get current logged in user proposals."
	api_version "1"
	description "Dustbin proposals Api.
	Authentication required.
	Client id required.
	Request Type :: GET"
	meta extra_info: {visible: true}
	def user_proposals
		@proposals = current_user.proposals.active_proposals.includes(:items, :pictures).order("updated_at DESC").paginate(page: @current_page, per_page: @per_page)
		@total_pages = (@proposals.count / @per_page.to_f).ceil
	end

	api :GET, "/v1/clients/:client_id/proposals/:id/dup_proposal", "Api to clone proposal data."
	api_version "1"
	description "Dustbin clone proposal data API.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :client_id, String, desc: "Client id", required: true
	param :id, String, desc: "Proposal Id", required: true
	meta extra_info: {visible: true}
	def dup_proposal
		@dup_proposal = @proposal.amoeba_dup
		@dup_proposal.save
	end

	private
	def proposal_params
		update_photo_params(params[:proposal][:pictures_attributes])
		params.require(:proposal).permit(:id, :name, :description, :start_date, :end_date, :payment_mode, :payment_term, :deposite_required, :deposite_amt, :client_id, :version, :status, :user_id, :slug, :payment_mode_start_milestone, :payment_mode_end_milestone, :payment_term_start_milestone, :payment_term_end_milestone, items_attributes:[:id, :name, :description, :cost_on, :quantity, :cost_per, :itemable_type, :itemable_id, :cost_on_start_milestone, :cost_on_end_milestone, :_destroy], pictures_attributes:[:id, :name, :photo, :manual_link, :imageable_type, :imageable_id, :_destroy])
	end

	def current_client
		@client = current_user.clients.active_clients.includes(:contacts).friendly.find(params[:client_id])
		unless @client
			render json: {status: 'error', code: 422, message: 'Client not found', data: []}, status: :unprocessable_entity
		end
	end

	def current_proposal
		@proposal = @client.proposals.active_proposals.includes(:items, :pictures).friendly.find(params[:id])
		unless @proposal.present?
			render json: {status: 'error', code: 422, message: 'Proposal not found', data: []}, status: :unprocessable_entity
		end
	end

	def set_pagination
		@per_page = params[:per_page] || 10
		@current_page = params[:page].present? ? params[:page][:number] : 1
	end

	def update_photo_params(pictures_attributes)
		pictures_attributes.each do |picture|
			if !picture['photo'].is_a?(ActionDispatch::Http::UploadedFile) && picture['photo'].present? && picture['photo']['value'].present?
				image_data_binary = Base64.decode64(picture['photo']['value'])
				temp_img_file = Tempfile.new(picture['photo']['filename'])
				temp_img_file.binmode
				temp_img_file << image_data_binary
				temp_img_file.rewind
				img_params = {:filename => picture['photo']['filename'], :type => picture['photo']['filetype'], :tempfile => temp_img_file}
				uploaded_file = ActionDispatch::Http::UploadedFile.new(img_params)
				picture.merge!(photo: uploaded_file, name: picture['photo']['filename']).permit(:photo)
			end
		end
	end
end
