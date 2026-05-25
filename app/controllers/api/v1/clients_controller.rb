class Api::V1::ClientsController < Api::V1::BaseController
	respond_to :json
	before_action :current_client, only: [:edit, :update, :show, :destroy, :dup_client, :client_projects, :invoices, :tasks]
	before_action :set_pagination, only: [:index, :client_projects, :invoices, :tasks]

	resource_description do
		short 'Dustbin Client api'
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
			http://localhost:3000/api/v1/clients

			== API Version

			Dustbin clients can access various versions of API by passing the Version number in the API Endpoint.
			Please Note, Currently the only available version is v1.

			== API Client Id

			Api are available to only listed clientels. Clients have to pass their client id in the header to access any api.
			Example: curl http://localhost:3000/api/v1/clients -H 'X-Dustbin-Client: XXXX XXXX XXXX XXXX'

			== API Authentication

			Some of the actions are clients generated and require a valid access token to be passed in the header.
			Dustbin uses OAUTH2 standards to authenticate a users credential. Pass the valid access token in the header to perform these action.
			Example: curl http://localhost:3000/api/v1/clients -H ''
			Valid Client Id is also required along with this.
		EOS
	end

	api :GET, "/v1/clients", "Api to get current user client list."
	api_version "1"
	description "Dustbin current logged in user client list.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :listing_type, String, desc: "Type of contract listing", required: false
	param :search, String, desc: "Search by parameters", required: false
	meta extra_info: {visible: true}
	def index
		if params[:listing_type].to_s == "Trash"
			@clients = current_user.clients.inactive_clients.includes(:contacts)
		else
			@clients = current_user.clients.active_clients.includes(:contacts)
		end
		if params[:search].present?
			@clients = @clients.where("business_name ilike ?", "%#{params[:search]}%")
		end
		@clients = @clients.order("updated_at desc").paginate(page: @current_page, per_page: @per_page)
		@total_pages = (@clients.count / @per_page.to_f).ceil
	end

	api :GET, "/v1/clients/new", "Api to init current user client."
	api_version "1"
	description "Dustbin current logged in user client initialization.
	Authentication required.
	Client id required.
	Request Type :: GET"
	meta extra_info: {visible: true}
	def new
		@client = current_user.clients.new
		@contacts = @client.contacts.new
	end

	api :POST, "/v1/clients", "Api to create current user client."
	api_version "1"
	description "Dustbin current logged in user client create.
	Authentication required.
	Client id required.
	Request Type :: POST"
	param :client, Hash, :desc => "client info" do
		param :business_name, String, :desc => "Business name of Client", :required => true
		param :address, String, :desc => "Address of Client", :required => false
		param :pin_code, String, :desc => "Pincode of Client", :required => false
		param :state, String, :desc => "State name of Client", :required => false
		param :city, String, :desc => "City name of Client", :required => false
		param :country, String, :desc => "Country name of Client", :required => false
		param :tax_id_type, String, :desc => "Tax ID type of Client", :required => false
		param :tax_id_number, String, :desc => "Tax ID number of Client", :required => false
		param :contacts_attributes, Array, :desc => "client contact info" do
			param :name, String, :desc => "Name of contact person", :required => true
			param :email, String, :desc => "Email of contact person", :required => true
			param :mobile_number, String, :desc => "Mobile number of contact person", :required => false
			param :primary_contact, String, :desc => "Primary contact person", :required => false
		end
	end
	meta extra_info: {visible: true}
	def create
		@client = current_user.clients.active_clients.build(client_params)
		if @client.save
			ActivityService.new('client.create', @client, current_user.id).process
		end
	end


	api :GET, "/v1/clients/:id/edit", "Api to edit current user client."
	api_version "1"
	description "Dustbin current logged in user client edit.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :id, String, :desc => "Client id", :required => true
	meta extra_info: {visible: true}
	def edit

	end

	api :PUT, "/v1/clients/:id", "Api to update current user client."
	api_version "1"
	description "Dustbin current logged in user client update.
	Authentication required.
	Client id required.
	Request Type :: PUT"
	param :id, String, :desc => "Client id", :required => true
	param :client, Hash, :desc => "client info" do
		param :business_name, String, :desc => "Business name of Client", :required => true
		param :address, String, :desc => "Address of Client", :required => false
		param :pin_code, String, :desc => "Pincode of Client", :required => false
		param :state, String, :desc => "State name of Client", :required => false
		param :city, String, :desc => "City name of Client", :required => false
		param :country, String, :desc => "Country name of Client", :required => false
		param :tax_id_type, String, :desc => "Tax ID type of Client", :required => false
		param :tax_id_number, String, :desc => "Tax ID number of Client", :required => false
		param :contacts_attributes, Array, :desc => "client contact info" do
			param :id, Integer, :desc => "Primary key of contact record", :required => false
			param :name, String, :desc => "Name of contact person", :required => true
			param :email, String, :desc => "Email of contact person", :required => true
			param :mobile_number, String, :desc => "Mobile number of contact person", :required => false
			param :primary_contact, String, :desc => "Primary contact person", :required => false
		end
	end
	meta extra_info: {visible: true}
	def update
		if @client.update(client_params)
			ActivityService.new('client.update', @client, current_user.id, {parameters: @client.previous_changes}).process
		end
	end

	api :GET, "/v1/clients/:id", "Api to show current user client."
	api_version "1"
	description "Dustbin current logged in user client show.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :id, String, :desc => "Client id", :required => true
	meta extra_info: {visible: true}
	def show

	end

	api :DELETE, "/v1/clients/:id", "Api for soft delete client."
	api_version "1"
	description "Dustbin current logged in user client delete.
	Authentication required.
	Client id required.
	Request Type :: DELETE"
	param :id, String, :desc => "Client id", :required => true
	meta extra_info: {visible: true}
	def destroy
		contract_exist = @client.contracts.active_contracts.present?
		if contract_exist
			render json: {status: 'error', code: 422, message: ["Your client is associated with contracts so not able to delete."], data: []}
		else
			if @client.update(deleted: true, deleted_from: @client.class.name)
				@client.contracts.active_contracts.update_all(deleted: true, deleted_from: @client.class.name)
				ActivityService.new('client.destroy', @client, current_user.id).process
				render json: {status: 'success', code: 200, message: "Client moved in Trash", data: [@client]}
			else
				render json: {status: 'error', code: 422, message: [@client.errors.messages], data: []}
			end
		end
	end

	api :GET, "/v1/clients/selection", "Api to list down current user client & project."
	api_version "1"
	description "Dustbin current user client & project list.
	Authentication required.
	Client id required.
	Request Type :: GET"
	meta extra_info: {visible: true}
	def selection
		@clients = current_user.clients.active_clients.order('id asc')
	end

	api :get, "/v1/clients/:id/dup_client", "Api to clone client data."
	api_version "1"
	description "Dustbin clone client data API.
	Authentication required.
	Client id required.
	Request Type :: get"
	param :id, String, :desc => "Client id", :required => true
	meta extra_info: {visible: true}
	def dup_client
		@dup_client = @client.amoeba_dup
		@dup_client.save
	end

	api :GET, "/v1/clients/:id/client_projects", "Api to show clients projects."
	api_version "1"
	description "Dustbin client projects API.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :id, String, :desc => "Client id", :required => true
	meta extra_info: {visible: true}
	def client_projects
		@projects = @client.projects.active_projects.includes(:proposal).order("updated_at DESC").paginate(page: @current_page, per_page: @per_page)
		@total_pages = (@projects.count / @per_page.to_f).ceil
	end

	api :GET, "/v1/clients/:id/invoices", "Api to show invoices"
	api_version "1"
	description "Dustbin client invoices API.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :id, String, :desc => "Client id", :required => true
	meta extra_info: {visible: true}
	def invoices
		@invoices = @client.invoices.active.includes(:items, :taxes).order("updated_at DESC").paginate(page: @current_page, per_page: @per_page)
		@total_pages = (@invoices.count / @per_page.to_f).ceil
	end

	api :GET, "/v1/clients/:id/tasks", "Api to show client tasks"
	api_version "1"
	description "Dustbin client tasks API.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :id, String, :desc => "Client id", :required => true
	meta extra_info: {visible: true}
	def tasks
		#@tasks = @client.tasks.order("updated_at DESC").paginate(page: @current_page, per_page: @per_page)
		#@total_pages = (@tasks.count / @per_page.to_f).ceil
	end

	private
	def client_params
		params.require(:client).permit(:id, :business_name, :address, :pin_code, :state, :city, :country, :tax_id_type, :tax_id_number, :user_id, :slug, contacts_attributes:[:id, :name, :email, :mobile_number, :primary_contact, :_destroy])
	end

	def current_client
		@client = current_user.clients.active_clients.includes(:contacts, :contracts).friendly.find(params[:id])
		unless @client
			render	json: { status: 'error', code: 422, message: ['Client not found.']}, status: :unprocessable_entity
		end
	end

	def set_pagination
		@per_page = params[:per_page] || 10
		@current_page = params[:page].present? ? params[:page][:number] : 1
	end
end
