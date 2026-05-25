class Api::V1::ContractsController < Api::V1::BaseController
	respond_to :json

	before_action :current_client, only: [:index, :new, :create, :edit, :update, :destroy, :settings, :send_verification_code, :verify_code, :send_contract, :sign_contract, :terms, :remind, :download_pdf]
	before_action :current_contract, only: [:edit, :update, :destroy, :settings, :send_verification_code, :verify_code, :send_contract, :sign_contract, :terms, :remind, :download_pdf]
	before_action :set_pagination, only: [:index, :user_contracts]
	before_action :find_client_contract, only: [:show]


	resource_description do
		short 'Dustbin Contract api'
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
			http://localhost:3000/api/v1/contracts

			== API Version

			Dustbin users can access various versions of API by passing the Version number in the API Endpoint.
			Please Note, Currently the only available version is v1.

			== API Client Id

			Api are available to only listed clients. clients have to pass their client id in the header to access any api.
			Example: curl http://localhost:3000/api/v1/contracts -H 'X-Dustbin-Client: XXXX XXXX XXXX XXXX'

			== API Authentication

			Some of the actions are users generated and require a valid access token to be passed in the header.
			Dustbin uses OAUTH2 standards to authenticate a users credential. Pass the valid access token in the header to perform these action.
			Example: curl http://localhost:3000/api/v1/contracts -H ''
			Valid Client Id is also required along with this.
		EOS
	end

	api :GET, "/v1/clients/:client_id/contracts", "Api to get current logged in users client contracts."
	api_version "1"
	description "Dustbin contracts Api.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :client_id, String, :desc => "Client id", :required => true
	param :search, Hash, desc: "Search contract" do
		param :text, String, desc: "Search by free text [by contract name]", required: false
		param :client_id, String, desc: "Search by client id", required: false
		param :status, String, desc: "Search by contract status"
	end
	meta extra_info: {visible: true}
	def index
		@contracts = @client.contracts.active_contracts.includes(:items).order("updated_at DESC").paginate(page: @current_page, per_page: @per_page)
		@total_pages = (@contracts.count / @per_page.to_f).ceil
	end

	api :GET, "/v1/clients/:client_id/contracts/new", "Api to init current logged in users client contract."
	api_version "1"
	description "Dustbin contracts Api.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :client_id, String, :desc => "Client id", :required => true
	meta extra_info: {visible: true}
	def new
		@contract = @client.contracts.new
		@item = @contract.items.new
	end

	api :POST, "/v1/clients/:client_id/contracts", "Api to create current logged in users client contract."
	api_version "1"
	description "Dustbin contracts Api.
	Authentication required.
	Client id required.
	Request Type :: POST"
	param :client_id, String, :desc => "Client id", :required => true
	param :contract, Hash, :desc => "contract info" do
		param :project_name, String, :desc => "Name of contract", :required => true
		param :start_date, String, :desc => "Start date of billing", :required => false
		param :end_date, String, :desc => "End date of billing", :required => false
		param :billing, String, :desc => "Billing", :required => true
		param :billing_start_milestone, String, desc: "if payment mode is selected as milestone", required: false
		param :billing_end_milestone, String, desc: "if payment mode is selected as milestone", required: false
		param :deposite_required, String, :desc => "Deposite required for contract", :required => true
		param :deposite_type, String, :desc => "Deposite type for contract", :required => true
		param :deposite_amt, String, :desc => "Deposite amount for contract", :required => true
		param :status, ['draft', 'inprogress'], :desc => "Status of contract", :required => false
		param :current_visited_tab, String, :desc => "Visited tab name", required: false

		param :items_attributes, Array, :desc => "items info" do
			param :description, String, desc: "Item description", required: true
			param :quantity, Integer, :desc => "quantity in period", required: true
			param :cost_on, String, desc: "cost on for items", required: true
			param :cost_per, String, :desc => "cost per quantity period", required: true
			param :itemable_type, String, desc: "From which class the item", required: false
			param :itemable_id, Integer, desc: "Primary key of temable class", required: false
			param :billing_start_milestone, String, desc: "if payment mode is selected as milestone", required: false
			param :billing_end_milestone, String, desc: "if payment mode is selected as milestone", required: false
		end
	end
	meta extra_info: {visible: true}
	def create
		@contract = @client.contracts.build(contract_params)
		@contract.user = current_user
		@contract.remote_ip = determine_ip
		logo = current_user.pictures.logo.active.first
		if logo.present?
			@contract.picture_id = logo.id
		end
		if @contract.save
			ActivityService.new('contract.create', @contract, current_user.id, {}, @client.id, @client.class.name).process
		end
	end

	api :GET, "/v1/clients/:client_id/contracts/:id", "Api to show contract"
	api_version "1"
	description "Dustbin show contract Api.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :client_id, String, :desc => "Client id", :required => true
	param :id, String, desc: "Contract id", required: true
	meta extra_info: {visible: true}
	def show
		
	end

	api :GET, "/v1/clients/:client_id/contracts/:id/edit", "Api to edit init current logged in users client contract."
	api_version "1"
	description "Dustbin contracts Api.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :client_id, String, :desc => "Client id", :required => true
	param :id, String, desc: "contract id", required: true
	meta extra_info: {visible: true}
	def edit

	end

	api :PUT, "/v1/clients/:client_id/contracts/:id", "Api to create current logged in users client contract."
	api_version "1"
	description "Dustbin contracts Api.
	Authentication required.
	Client id required.
	Request Type :: PUT"
	param :client_id, String, :desc => "Client id", :required => true
	param :id, String,desc: "contract primary key", required: true
	param :contract, Hash, :desc => "contract info" do
		param :project_name, String, :desc => "Name of contract", :required => false
		param :start_date, String, :desc => "Start date of billing", :required => false
		param :end_date, String, :desc => "End date of billing", :required => false
		param :billing, String, :desc => "Billing", :required => false
		param :billing_start_milestone, String, desc: "if payment mode is selected as milestone", required: false
		param :billing_end_milestone, String, desc: "if payment mode is selected as milestone", required: false
		param :deposite_required, String, :desc => "Deposite required for contract", :required => false
		param :deposite_type, String, :desc => "Deposite type for contract", :required => false
		param :deposite_amt, String, :desc => "Deposite amount for contract", :required => false
		param :status, ['draft', 'inprogress'], :desc => "Status of contract", :required => false
		param :terms_by, ['dustbin', 'user', 'both'], desc: "Terms decision", required: false
		param :current_visited_tab, String, :desc => "Visited tab name", required: false
		
		param :items_attributes, Array, :desc => "items info" do
			param :id, Integer, desc: "primary key of item", required: false
			param :description, String, desc: "Item description", required: true
			param :quantity, Integer, :desc => "quantity in period", required: true
			param :cost_per, String, :desc => "cost per quantity period", required: true
			param :itemable_type, String, desc: "From which class the item", required: false
			param :itemable_id, Integer, desc: "Primary key of temable class", required: false
			param :billing_start_milestone, String, desc: "if payment mode is selected as milestone", required: false
			param :billing_end_milestone, String, desc: "if payment mode is selected as milestone", required: false
		end
		param :settings_attributes, Array, :desc => "contract settings" do
			param :id, Integer, desc: "primary key of setting", required: false
			param :key, String, desc: "setting details", required: false
			param :key_types, String, desc: "setting details", required: false
			param :default_key_type, String, desc: "setting details", required: false
			param :value, String, desc: "setting details", required: false
			param :input_type, String, desc: "setting details", required: false
			param :key1, String, desc: "setting details", required: false
			param :key1_types1, String, desc: "setting details", required: false
			param :default_key_type1, String, desc: "setting details", required: false
			param :value1, String, desc: "setting details", required: false
			param :input_type1, String, desc: "setting details", required: false
			param :key2, String, desc: "setting details", required: false
			param :key2_types2, String, desc: "setting details", required: false
			param :default_key_type2, String, desc: "setting details", required: false
			param :value2, String, desc: "setting details", required: false
			param :input_type2, String, desc: "setting details", required: false
			param :key3, String, desc: "setting details", required: false
			param :key3_types3, String, desc: "setting details", required: false
			param :default_key_type3, String, desc: "setting details", required: false
			param :value3, String, desc: "setting details", required: false
			param :input_type3, String, desc: "setting details", required: false
			param :key4, String, desc: "setting details", required: false
			param :key4_types4, String, desc: "setting details", required: false
			param :default_key_type4, String, desc: "setting details", required: false
			param :value4, String, desc: "setting details", required: false
			param :input_type4, String, desc: "setting details", required: false
			param :key5, String, desc: "setting details", required: false
			param :key5_types5, String, desc: "setting details", required: false
			param :default_key_type5, String, desc: "setting details", required: false
			param :value5, String, desc: "setting details", required: false
			param :input_type5, String, desc: "setting details", required: false
		end
	end
	param :term, Hash, :desc => "Term info", required: false do
		param :id, String, desc: "Primary key of terms", required: false
		param :data_html, String, desc: "HTML Code of Terms", required: true
	end
	meta extra_info: {visible: true}
	def update
		@can_update = @contract.can_update?
		if @can_update
			if @contract.update(contract_params)
				if @contract.terms_by.to_s == "dustbin"
					@contract.update_columns(term_id: '') if @contract.term.present?
				elsif params[:term].present? && @contract.terms_by.to_s == "user"
					terms = current_user.terms.active
					if terms.present? && params[:term][:id].present?
						term = terms.find_by_id(params[:term][:id])
						term.update(term_params)
					elsif terms.present? && !params[:term][:id].present?
						terms.update(status: Term.statuses[:inactive])
						term = current_user.terms.new(term_params)
						term.save
					else
						term = current_user.terms.new(term_params)
						term.save
					end
					
					@contract.update_columns(term_id: term.id)
					@contract.settings.destroy_all
				end
				if @contract.is_object_modfied?
					ActivityService.new('contract.update', @contract, current_user.id, {parameters: @contract.previous_changes}, @client.id, @client.class.name).process
				end
			end
		end
	end

	api :DELETE, "/v1/clients/:client_id/contracts/:id", "Api for soft delete contract."
	api_version "1"
	description "Dustbin current logged in user client contract delete.
	Authentication required.
	Client id required.
	Request Type :: DELETE"
	param :client_id, String, desc: "Client Id", required: true
	param :id, String, desc: "contract Id", required: true
	meta extra_info: {visible: true}
	def destroy
		if @contract.update(deleted: true, deleted_from: @contract.class.name)
			ActivityService.new('contract.destroy', @contract, current_user.id, {}, @client.id, @client.class.name).process
			render json: {status: 'success', code: 200, message: "Contract moved in Trash", data: [@contract]}
		else
			render json: {status: 'error', code: 422, message: [@contract.errors.messages], data: []}
		end
	end

	api :GET, "/v1/contracts/user_contracts", "Api to get current logged in user contracts."
	api_version "1"
	description "Dustbin contracts Api.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :listing_type, String, desc: "Type of contract listing", required: false
	param :search, String, desc: "search params by business name", required: false
	meta extra_info: {visible: true}
	def user_contracts
		if params[:listing_type].to_s == "Trash"
			@contracts = current_user.contracts.inactive_contracts.includes(:items, :client).where("deleted_from = ?", 'Contract')
		else
			@contracts = current_user.contracts.active_contracts.includes(:items, :client)
			@client_contracts  = Contract.includes(:items, :client).where("tenant_ids @> ? or authorized_emails @> ?", "{#{current_user.id}}", "{#{current_user.email}}")
			@contracts = @contracts.or(@client_contracts)
		end
		if params[:search].present?
			@contracts = @contracts.where("project_name ilike ?", "%#{params[:search]}%")
		end
		@contracts = @contracts.order("updated_at DESC").paginate(page: @current_page, per_page: @per_page)
		@total_pages = (@contracts.count / @per_page.to_f).ceil
	end

	api :GET, "/v1/clients/:client_id/contracts/:id/settings", "Api to get current logged in user contract settings."
	api_version "1"
	description "Dustbin contract setting Api.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :client_id, String, desc: "Client Id", required: true
	param :id, String, desc: "contract Id", required: true
	param :reset, String,desc: "reset default settings", required: false
	meta extra_info: {visible: true}
	def settings
		rules = Rule.includes(:sub_rules).where("for_class = ?", "Contract").order("sort_order ASC")
		if @contract.settings.present? && (params['reset'].to_s == "" or params['reset'].to_s == "NO")
			@settings = @contract.settings.order("created_at ASC")
		else
			rules.each do |rule|
				if params['reset'] == "YES"
					@setting = @contract.settings.find_by(key: rule.key)
				else
					@setting = @contract.settings.new()
				end

				@setting.key = rule.key
				@setting.text = rule.text
				if rule.key == "EXPIRATION_DATE"
					@setting.value = ''
				else
					@setting.value = rule.selected
				end
				@setting.input_type = rule.input_type
				if rule.sub_rules.present?
					rule.sub_rules.each_with_index do |sub_rule, index|
						@setting.write_attribute("key#{index+1}".intern, sub_rule.key)
						@setting.write_attribute("key#{index+1}_types#{index+1}".intern, sub_rule.key_types)
						@setting.write_attribute("default_key_type#{index+1}".intern, sub_rule.default_key_type)
						@setting.write_attribute("text#{index+1}".intern, sub_rule.text)
						@setting.write_attribute("value#{index+1}".intern, sub_rule.selected)
						@setting.write_attribute("input_type#{index+1}".intern, sub_rule.input_type)
					end
				end
				@setting.save
			end
			@settings = @contract.settings.reload.order("created_at ASC")
		end
		@term = @contract.term || current_user.terms.active.first
	end

	api :GET, "/v1/clients/:client_id/contracts/:id/send_verification_code", "Api for send code via sms or email."
	api_version "1"
	description "Dustbin Send OTP API.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :client_id, String, desc: "Client Id", required: true
	param :id, String, desc: "contract Id", required: true
	param :mobile_number, String, desc: "User Mobile number. should be with country code", required: true
	meta extra_info: {visible: true}
	def send_verification_code
		otp_service = CodeService.new(params, @contract.user_id, 'contractor', 'Contract_Verification', current_user.id)
		@code, @message = otp_service.send_OTP
		@sms_gateway_response = @code.present? ? @code.gateway_response.to_s.split("|") : []
	end

	api :GET, "/v1/clients/:client_id/contracts/:id/verify_code", "Api for verify OTP."
	api_version "1"
	description "Dustbin Verify OTP API.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :client_id, String, desc: "Client Id", required: true
	param :id, String, desc: "contract Id", required: true
	param :code, String, desc: "One time password", required: true
	meta extra_info: {visible: true}
	def verify_code
		code = CodeService.new(params, @contract.user_id, 'contractor', 'Contract_Verification', current_user.id)
		@code, @message = code.verify_otp
	end

	api :POST, "/v1/clients/:client_id/contracts/:id/send_contract", "Api to send contract to client by email."
	api_version "1"
	description "Dustbin send contract Api.
	Authentication required.
	Client id required.
	Request Type :: POST"
	param :client_id, String, :desc => "Client id", :required => true
	param :id, String, desc: "Contract id", required: true
	param :email, Hash, :desc => "Contract email to client contacts" do
		param :ids, Array, desc: "Client contact ids", required: true
		param :subject, String, desc: "Subject for email", required: true
		param :body, String, desc: "Email body", required: true
		param :cc, Array, desc: "CC another email that does not included in contacts.", required: false
	end
	meta extra_info: {visible: true}
	def send_contract
		begin
			email = {contact_ids: params[:email][:ids], subject: params[:email][:subject], body: params[:email][:body], cc: params[:email][:cc]}
			MailerWorker.perform_async({user_id: current_user.id, client_id: @client.id, object_id: @contract.id, type: 'send_contract', email: email})
			@contract.update(status: Contract.statuses['sent'])
			ActivityService.new('contract.send_contract', @contract, current_user.id, {}, @client.id, @client.class.name).process

			NotificationWorker.perform_async({note_type_id: @contract.id, current_user: current_user.id, note_type: 'Contract', action: 'send_contract'})
			
			render json: {status: "success", code: 200, message: "Contract send successfully.", data: []}
		rescue Exception => e
			render json: {status: "error", code: 500, message: e.message, data: []}, status: :unprocessable_entity
		end
	end

	api :POST, "/v1/clients/:client_id/contracts/:id/sign_contract", "Api to sign e-contract"
	api_version "1"
	description "Dustbin e-contract sign API.
	Authentication required.
	Client id required.
	Request Type :: POST"
	param :client_id, String, desc: "Client id", required: true
	param :id, String, desc: "Contract id", required: true
	param :e_sign, Hash, :desc => "contract info", required: true do
		param :created_by_dustbin, ['YES', 'NO'], desc: "Sign created by dustbin", required: false
		param :picture_attributes, Hash, desc: "e-sign info", require: true do
			param :name, String, desc: "Name of picture", required: false
			param :manual_link, String, desc: "Sign image URL", required: false
		end
	end
	meta extra_info: {visible: true}
	def sign_contract
		existing_sign = current_user.e_signs.user.active.first
		if existing_sign.present?
			@manual_link = existing_sign.picture.photo_url
		else
			@user_sign = current_user.e_signs.build(e_sign_params)
			@user_sign.default_sign(current_user, 'User', 'user')
			@user_sign.save
			@manual_link = @user_sign.picture.photo_url
		end
		contractor_sign = @contract.e_signs.contractor.active.first
		if contractor_sign.present?
			@flag = true
			contractor_sign.picture.manual_link = @manual_link
			contractor_sign.save
		else
			existing_sign = current_user.e_signs.user.active.first
			if existing_sign.present?
				@e_sign = @contract.e_signs.build(contract_e_sign_params)
			else
				@e_sign = @contract.e_signs.build(e_sign_params)
			end
			@e_sign.picture.manual_link = @manual_link
			@e_sign.default_sign(current_user, 'Contract', 'contractor')
			@e_sign.save
			@flag = false
		end
		logo = current_user.pictures.logo.active.first
		if logo.present? && !@contract.picture_id.present?
			@contract.update_column(:picture_id, logo.id)
		end
	end

	api :GET, "/v1/clients/:client_id/contracts/:id/remind", "Api to send contract remainder to client by email."
	api_version "1"
	description "Dustbin send contract remainder Api.
	Authentication required.
	Client id required.
	Request Type :: POST"
	param :client_id, String, desc: "Client id", required: true
	param :id, String, desc: "Contract id", required: true
	meta extra_info: {visible: true}
	def remind
		MailerWorker.perform_async({user_id: current_user.id, client_id: @client.id, object_id: @contract.id, type: 'remind_contract'})
		NotificationWorker.perform_async({note_type_id: @contract.id, current_user: current_user.id, note_type: 'Contract', action: 'send_remind'})
		render json: {status: "success", code: 200, message: "Contract reminder send successfully.", data: []}
	end

	api :GET, "/v1/clients/:client_id/contracts/:id/download_pdf", "Api to download contract PDF"
	api_version "1"
	description "Dustbin contract download PDF.
	Authentication required.
	Client id required.
	Request Type :: POST"
	param :client_id, String, desc: "Client id", required: true
	param :id, String, desc: "Contract id", required: true
	meta extra_info: {visible: true}
	def download_pdf
		pdf_service = PdfService.new(@contract)
		@pdf_terms = pdf_service.terms_json_data
		@pdf_terms_decision = pdf_service.terms_decision
		pdf_html = ActionController::Base.new.render_to_string(template: 'api/v1/contracts/download_pdf.pdf.erb', layout: 'layouts/pdf.html.erb', locals: {contract: @contract, client: @client, pdf_terms: @pdf_terms, pdf_terms_decision: @pdf_terms_decision })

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

		send_data pdf, filename: "#{@contract.project_name.to_s.gsub(" ", "_").downcase}.pdf", :disposition => 'attachment'
	end

	private
	def contract_params
		params.require(:contract).permit(:id, :project_name, :start_date, :end_date, :billing, :billing_start_milestone, :billing_end_milestone, :deposite_required, :deposite_type, :deposite_amt, :client_id, :status, :deleted, :slug, :terms_by, :current_visited_tab, :picture_id, items_attributes: [:id, :description, :cost_on, :cost_per, :quantity, :itemable_type, :itemable_id, :billing_start_milestone, :billing_end_milestone, :_destroy], settings_attributes: [:id, :key, :key_types, :default_key_type, :value, :input_type, :key1, :key1_types1, :default_key_type1, :value1, :input_type1, :key2, :key2_types2, :default_key_type2, :value2, :input_type2, :key3, :key3_types3, :default_key_type3, :value3, :input_type3, :key4, :key4_types4, :default_key_type4, :value4, :input_type4, :key5, :key5_types5, :default_key_type5, :value5, :input_type5, :_destroy])
	end

	def e_sign_params
		update_photo_params(params[:e_sign][:picture_attributes])
		params.require(:e_sign).permit(:id, :authorized_person_type, :authorized_person_name, :created_by_dustbin, :sign_date, picture_attributes: [:id, :name, :photo, :_destroy])
	end

	def contract_e_sign_params
		params.require(:e_sign).permit(:id, :authorized_person_type, :authorized_person_name, :created_by_dustbin, :sign_date, picture_attributes: [:id, :name, :manual_link, :_destroy])
	end

	def current_client
		@client = current_user.clients.active_clients.includes(:contacts).friendly.find(params[:client_id])
		unless @client
			render json: {status: 'error', code: 422, message: 'Client not found', data: []}, status: :unprocessable_entity and return
		end
	end

	def current_contract
		@contract = @client.contracts.active_contracts.includes(:items, :emails, :settings, :user, [{e_signs: :picture},{e_signs: :codes}]).friendly.find(params[:id])
		unless @contract.present?
			render json: {status: 'error', code: 422, message: 'Contract not found', data: []}, status: :unprocessable_entity and return
		end
	end

	def set_pagination
		@per_page = params[:per_page] || 10
		@current_page = params[:page].present? ? params[:page][:number] : 1
	end

	def update_photo_params(picture)
		if picture.present?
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

	def find_client_contract
		@client = Client.active_clients.includes(:contacts).friendly.find(params[:client_id])
		if @client
			@contract = @client.contracts.active_contracts.includes(:items, :emails, :settings, :user, [{e_signs: :picture},{e_signs: :codes}]).friendly.find(params[:id])
		end
	end

	def term_params
		params.require(:term).permit(:id, :data_html)
	end
end
