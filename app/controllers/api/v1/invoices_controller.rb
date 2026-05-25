class Api::V1::InvoicesController < Api::V1::BaseController
	respond_to :json
	
	before_action :set_pagination, only: [:index]
	before_action :current_client, only: [:new]
	before_action :current_invoice, only: [:show, :edit, :update, :destroy, :dup_invoice, :review, :send_invoice, :download_pdf]
	

	resource_description do
		short 'Dustbin Invoice api'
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
			http://localhost:3000/api/v1/invoices

			== API Version

			Dustbin clients can access various versions of API by passing the Version number in the API Endpoint.
			Please Note, Currently the only available version is v1.

			== API Client Id

			Api are available to only listed clientels. Clients have to pass their client id in the header to access any api.
			Example: curl http://localhost:3000/api/v1/invoices -H 'X-Dustbin-Client: XXXX XXXX XXXX XXXX'

			== API Authentication

			Some of the actions are clients generated and require a valid access token to be passed in the header.
			Dustbin uses OAUTH2 standards to authenticate a users credential. Pass the valid access token in the header to perform these action.
			Example: curl http://localhost:3000/api/v1/invoices -H ''
			Valid Client Id is also required along with this.
		EOS
	end

	api :GET, "/v1/invoices", "Api to get current user invoices list."
	api_version "1"
	description "Dustbin api for user invoice list.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :listing_type, String, desc: "Type of invoice listing", required: false
	param :search, String, desc: "search invoice by status", required: false
	meta extra_info: {visible: true}
	def index
		if params[:listing_type].to_s == "Trash"
			@invoices = current_user.invoices.inactive.includes(:items, :taxes, :client).where("deleted_from = ?", 'Invoice')
			@client_invoices  = Invoice.inactive.includes(:items, :taxes, :client).where("tenant_ids @> ? or authorized_emails @> ?", "{#{current_user.id}}", "{#{current_user.email}}").where("deleted_from = ?", 'Invoice')
		else
			@invoices = current_user.invoices.active.includes(:items, :taxes, :client)
			@client_invoices  = Invoice.active.includes(:items, :taxes, :client).where("tenant_ids @> ? or authorized_emails @> ?", "{#{current_user.id}}", "{#{current_user.email}}")	
		end	
		if params[:search].present?
			@invoices = @invoices.where("status ilike ?", "%#{params[:search]}%")
		end

		@invoices = @invoices.or(@client_invoices)
		@invoices = @invoices.order('updated_at DESC').paginate(page: @current_page, per_page: @per_page)
		@total_pages = (@invoices.count / @per_page.to_f).ceil
	end

	api :GET, "/v1/invoices/new", "Api to init current user invoice."
	api_version "1"
	description "Dustbin API for invoice initialization.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :client_id, String, :desc => "Client id", :required => true
	meta extra_info: {visible: true}
	def new
		@invoice = current_user.invoices.new
		@invoice.client = @client
		@items = @invoice.items.new
	end

	api :POST, "/v1/invoices", "Api to create invoice."
	api_version "1"
	description "Dustbin API to create invoice.
	Authentication required.
	Client id required.
	Request Type :: POST"
	param :invoice, Hash, desc: "invoice info" do
		param :client_id, String, desc: "Client id", :required => true
		param :discount_type, String, desc: "discount types percentage or rupee", required: false
		param :discount_amt, Integer, desc: "amount of discount", required: false
		param :note, String, desc: "Notes for Invoice", required: false
		param :issue_date, String, desc: "sent date of invoice", required: false
		param :status, ['draft', 'inprogress'], desc: "status of invoice", required: false
		param :current_visited_tab, String, desc: "current visited tab name", required: false

		param :items_attributes, Array, :desc => "client contact info" do
			param :description, String, desc: "Item description", required: true
			param :quantity, Integer, :desc => "quantity in period", required: true
			param :cost_per, String, :desc => "cost per quantity period", required: true
			param :cost_on, String, desc: "cost on for items", required: true
			
			param :itemable_type, String, desc: "From which class the item", required: false
			param :itemable_id, Integer, desc: "Primary key of temable class", required: false
			
			param :taxes_attributes, Array, desc: "Tax details for invoice" do 
				param :name, String, desc: "type of tax", required: true
				param :tax_type, ["percentage", "rupee"], desc: "percentage apply on tax", required: true
				param :tax_amt, Integer, desc: "It contains percentage or raw amount", required: true
			end
		end
	end
	meta extra_info: {visible: true}
	def create
		@invoice = current_user.invoices.build(invoice_params)
		@invoice.name = @invoice.set_invoice_name
		logo = current_user.pictures.logo.active.first
		if logo.present?
			@invoice.picture_id = logo.id
		end
		if @invoice.save
			ActivityService.new('invoice.create', @invoice, current_user.id, {}, @invoice.client.id, @invoice.client.class.name).process
		end
	end

	api :GET, "/v1/invoices/:id", "Api to show invoice"
	api_version "1"
	description "Dustbin show invoice Api.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :id, String, desc: "Invoice primary key", required: true
	meta extra_info: {visible: true}
	def show
		@client = @invoice.client
		@taxes = @invoice.taxes
	end

	api :GET, "/v1/invoices/:id/edit", "Api to edit invoice"
	api_version "1"
	description "Dustbin to edit invoice.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :id, String, desc: "Invoice primary key", required: true
	meta extra_info: {visible: true}
	def edit

	end

	api :PUT, "/v1/invoices/:id", "Api to update invoice."
	api_version "1"
	description "Dustbin API to update invoice.
	Authentication required.
	Client id required.
	Request Type :: PUT"
	param :id, String,desc: "invoice primary key", required: true
	param :invoice, Hash, :desc => "invoice info" do
		param :id, String,desc: "invoice primary key", required: true
		param :client_id, String, :desc => "Client id", :required => true
		param :discount_type, String, desc: "type of discount", required: false
		param :discount_amt, Integer, desc: "amount of discount", required: false
		param :picture_id, String, desc: 'Invoice logo id', required: false
		
		param :items_attributes, Array, :desc => "client contact info" do
			param :id, Integer, desc: "primary key of item", required: false
			param :description, String, desc: "Item description", required: true
			param :quantity, Integer, :desc => "quantity in period", required: true
			param :cost_per, String, :desc => "cost per quantity period", required: true
			param :cost_on, String, desc: "cost on for items", required: true

			param :itemable_type, String, desc: "From which class the item", required: false
			param :itemable_id, Integer, desc: "Primary key of temable class", required: false
			
			param :taxes_attributes, Array, desc: "Tax details for invoice" do 
				param :id, Integer, desc: "primary key of tax", required: false
				param :name, String, desc: "type of tax", required: true
				param :tax_type, ["percentage", "rupee"], desc: "percentage apply on tax", required: true
				param :tax_amt, Integer, desc: "It contains percentage or raw amount", required: true
			end
		end

		param :taxes_attributes, Array, desc: "Tax details for invoice" do 
			param :name, String, desc: "type of tax", required: false
			param :tax_type, ["percentage", "rupee"], desc: "percentage apply on tax", required: false
			param :tax_amt, Integer, desc: "It comntains percentage or raw amount", required: false
		end
	end
	meta extra_info: {visible: true}
	def update
		@invoice.update(invoice_params)
	end

	api :DELETE, "/v1/invoices/:id", "Api for soft delete invoice."
	api_version "1"
	description "Dustbin to delete invoice.
	Authentication required.
	Client id required.
	Request Type :: DELETE"
	param :id, String, desc: "invoice primary key", required: true
	meta extra_info: {visible: true}
	def destroy
		if @invoice.update(deleted: true, deleted_from: @invoice.class.name)
			ActivityService.new('invoice.destroy', @invoice, current_user.id, {}, @invoice.client.id, @invoice.client.class.name).process

			render json: {status: 'success', code: 200, message: "Invoice moved in Trash", data: [@invoice]}
		else
			render json: {status: 'error', code: 422, message: [@invoice.errors.messages], data: []}
		end
	end

	api :GET, "/v1/invoices/:id/dup_invoice", "Api to clone invoice data."
	api_version "1"
	description "Dustbin clone invoice data API.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :id, String, desc: "invoice Id", required: true
	meta extra_info: {visible: true}
	def dup_invoice
		@new_invoice = @invoice.amoeba_dup
		@new_invoice.status = Invoice.statuses['inprogress']
		@new_invoice.current_visited_tab = Invoice.current_visited_tabs['invoice']
		@new_invoice.save
	end

	api :GET, "/v1/invoices/:id/review", "Api to show invoice"
	api_version "1"
	description "Dustbin review invoice Api.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :id, String, desc: "Invoice primary key", required: true
	meta extra_info: {visible: true}
	def review
		@client = @invoice.client
		@taxes = @invoice.taxes
	end

	api :POST, "/v1/invoices/:id/send_invoice", "Api to send invoice"
	api_version "1"
	description "Dustbin send invoice Api.
	Authentication required.
	Client id required.
	Request Type :: POST"
	param :id, String, desc: "Invoice primary key", required: true
	param :email, Hash, :desc => "Invoice email to client contacts" do
		param :ids, Array, desc: "Client contact ids", required: true
		param :subject, String, desc: "Subject for email", required: true
		param :body, String, desc: "Email body", required: true
		param :cc, Array, desc: "CC another email that does not included in contacts.", required: false
	end
	def send_invoice
		begin
			@client = @invoice.client
			if @invoice.user != current_user
				render json: {status: 'error', code: 422, message: ['You are not allowed to send invoice'], data: []}, status: :unprocessable_entity and return
			end
			if params[:email].present?
				email = {contact_ids: params[:email][:ids], subject: params[:email][:subject], body: params[:email][:body], cc: params[:email][:cc]}
			elsif @invoice.emails.present?
				email_record = @invoice.emails.last
				email = {subject: email_record.subject, body: email_record.body, cc: email_record.cc, from: email_record.from, to: email_record.to}
			end
			MailerWorker.perform_async({user_id: current_user.id, client_id: @client.id, object_id: @invoice.id, type: 'send_invoice', email: email})

			issue_date = @invoice.issue_date.present? ? @invoice.issue_date : Time.now
			@invoice.update_columns(status: Invoice.statuses['sent'], issue_date: issue_date)

			ActivityService.new('invoice.send_invoice', @invoice, current_user.id, {}, @client.id, @client.class.name).process
			NotificationWorker.perform_async({note_type_id: @invoice.id, current_user: current_user.id, note_type: 'Invoice', action: 'send_invoice'})
			
			render json: {status: "success", code: 200, message: "Invoice send successfully.", data: []}
		rescue Exception => e
			render json: {status: "error", code: 500, message: e.message, data: []}, status: :unprocessable_entity
		end
	end


	api :GET, "/v1/invoices/:id/download_pdf", "Api to download Invoice PDF"
	api_version "1"
	description "Dustbin invoice download PDF.
	Authentication required.
	Client id required.
	Request Type :: POST"
	param :id, String, desc: "invoice id", required: true
	meta extra_info: {visible: true}
	def download_pdf
		@client = @invoice.client

		pdf_html = ActionController::Base.new.render_to_string(template: 'api/v1/invoices/download_pdf.pdf.erb', layout: 'layouts/pdf.html.erb', locals: {invoice: @invoice, client: @client, items: @invoice.items, taxes: @invoice.taxes, logo_url: @invoice.logo_url})

		pdf = WickedPdf.new.pdf_from_string(pdf_html,
				:margin => { :top => 16, :bottom => 35, :left => 0, :right => 0},
				:page_size => 'Letter',
				:background => true,
				:spacing => 30,
				footer: {
					content:
					 render_to_string(
						'layouts/pdf_footer',
						layout: 'layouts/pdf.html.erb'
					)
				}
			)

		ActivityService.new('invoice.download_pdf', @invoice, current_user.id, {}, @client.id, @client.class.name).process

		send_data pdf, filename: "DustbinWork_#{Time.now.strftime("%d%m%Y%H%M").to_s}_#{@invoice.invoice_num.to_s}.pdf", :disposition => 'attachment'
	end

	private
	def invoice_params
		params.require(:invoice).permit(:id, :client_id, :project_id, :user_id, :discount_type, :discount_amt, :paid_amt, :unpaid_amt, :note, :issue_date, :status, :current_visited_tab, :picture_id, items_attributes: [:id, :name, :description, :cost_on, :quantity, :cost_per, :cost_on_start_milestone, :itemable_type, :itemable_id, :cost_on_end_milestone, :_destroy, taxes_attributes: [:id, :name, :tax_type, :tax_amt, :_destroy]], taxes_attributes: [:id, :name, :tax_type, :tax_amt, :_destroy])
	end

	def set_pagination
		@per_page = params[:per_page] || 10
		@current_page = params[:page].present? ? params[:page][:number] : 1
	end

	def current_invoice
		@invoice = nil
		invoice = Invoice.active.includes(:items, :taxes, :client, :user).friendly.find(params[:id])
		if invoice.present?
			if invoice.user == current_user
				@invoice = invoice
			elsif invoice.user != current_user && (invoice.tenant_ids.include?(current_user.id) || invoice.authorized_emails.include?(current_user.email))
				@invoice = invoice
			end
		end
		
		unless @invoice
			render	json: { status: 'error', code: 422, message: ['Invoice not found.']}, status: :unprocessable_entity
		end
	end

	def current_client
		@client = current_user.clients.active_clients.includes(:contacts).friendly.find(params[:client_id])
		unless @client
			render	json: { status: 'error', code: 422, message: ['Client not found.']}, status: :unprocessable_entity
		end
	end
end
