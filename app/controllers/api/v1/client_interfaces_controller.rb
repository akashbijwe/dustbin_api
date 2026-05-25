class Api::V1::ClientInterfacesController < Api::V1::BaseController
	respond_to :json

	before_action :authorized_proposal_by_emails, only: [:set_status, :edit_proposal, :update_proposal, :send_negotiation, :sign_contract, :send_verification_code, :verify_code, :reject_contract, :download_pdf]
	before_action :set_proposal_versions, only: [:edit_proposal, :update_proposal]

	api :GET, "/v1/clients/:client_id/proposals/:proposal_id/client_interfaces/edit_proposal", "Api to edit init current logged in users client proposal."
	api_version "1"
	description "Dustbin proposals Api.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :client_id, String, desc: "Client id", required: true
	param :proposal_id, String, desc: "Proposal Id", required: true
	meta extra_info: {visible: true}
	def edit_proposal
		@proposal = @record
	end

	api :PUT, "/v1/clients/:client_id/proposals/:proposal_id/client_interfaces/update_proposal", "Api to update current logged in users client proposal."
	api_version "1"
	description "Dustbin proposals Api.
	Authentication required.
	Client id required.
	Request Type :: PUT"
	param :client_id, String, :desc => "Client id", :required => true
	param :proposal_id, String, desc: "proposal primary key", required: true
	param :proposal, Hash, :desc => "Proposal info" do
		param :name, String, :desc => "Name of Proposal", :required => false
		param :description, String, :desc => "Description of Proposal", :required => false
		param :start_date, String, :desc => "Start date of billing", :required => false
		param :end_date, String, :desc => "End date of billing", :required => false
		param :payment_mode, String, :desc => "Payment mode of billing", :required => false
		param :payment_term, String, :desc => "Payment term of billing", :required => false
		param :deposite_required, String, :desc => "Deposite required for proposal", :required => false
		param :deposite_amt, String, :desc => "Deposite amount for proposal", :required => false
		param :status, ['negotiate'], :desc => "Status of proposal", :required => true

		param :items_attributes, Array, :desc => "client contact info" do
			param :id, Integer, desc: "primary key of item", required: false
			param :name, String, :desc => "name of task", required: true
			param :cost_on, String, :desc => "cost on period", required: true
			param :quantity, Integer, :desc => "quantity in period", required: true
			param :cost_per, String, :desc => "cost per quantity period", required: true
			param :itemable_type, String, desc: "From which class the item", required: false
			param :itemable_id, Integer, desc: "Primary key of temable class", required: false
		end
	end
	meta extra_info: {visible: true}
	def update_proposal
		@proposal = @record
		@proposal.update(proposal_params)
		@proposal.set_tenant_information(current_user)
		@proposal.log_version(current_user.id)
	end

	api :PUT, "/v1/clients/:client_id/proposals/:proposal_id/client_interfaces/set_status", "Api to set proposal status by client."
	api_version "1"
	description "API to set proposal status by client.
	Authentication required.
	Client id required.
	Request Type :: PUT"
	param :client_id, String, desc: "Client id", required: true
	param :proposal_id, String, desc: "Proposal Id", required: true
	param :status, ['approved','rejected'], desc: "Accept & Reject set for proposal", required: true
	meta extra_info: {visible: true}
	def set_status
		@proposal = @record
		status = Proposal.statuses[params[:status].downcase]
		if @proposal.update(status: status)
			@proposal.set_tenant_information(current_user)
			@proposal.create_project if @proposal.approved?
			render json: {status: "success", code: 200, message: "Proposal #{@proposal.status} successfully.", data: []}
		else
			render json: {status: "error", code: 500, message: [@proposal.errors.messages], data: []}, status: :unprocessable_entity
		end
	end

	api :POST, "/v1/clients/:client_id/proposals/:proposal_id/client_interfaces/send_negotiation", "Api to send proposal to client by email."
	api_version "1"
	description "Dustbin send proposal Api.
	Authentication required.
	Client id required.
	Request Type :: POST"
	param :client_id, String, :desc => "Client id", :required => true
	param :proposal_id, String, desc: "Proposal id", required: true
	param :user_id, String, desc: "User id", required: true
	meta extra_info: {visible: true}
	def send_negotiation
		begin
			@proposal = @record
			email = {user_id: params[:user_id]}
			MailerWorker.perform_async({sender_id: current_user.id, client_id: @client.id, proposal_id: @proposal.id, type: 'send_negotiation', email: email})
			render json: {status: "success", code: 200, message: "Proposal send successfully.", data: []}
		rescue Exception => e
			render json: {status: "error", code: 500, message: e.message, data: []}, status: :unprocessable_entity
		end
	end

	api :POST, "/v1/clients/:client_id/contracts/:contract_id/client_interfaces/sign_contract", "Api to sign e-contract by client"
	api_version "1"
	description "Dustbin client e-contract sign API.
	Authentication required.
	Client id required.
	Request Type :: POST"
	param :client_id, String, desc: "Client id", required: true
	param :contract_id, String, desc: "Contract id", required: true
	param :e_sign, Hash, :desc => "contract info" do
		param :created_by_dustbin, ['YES', 'NO'], desc: "Sign created by dustbin", required: false
		param :picture_attributes, Hash, desc: "e-sign info" do
			param :name, String, desc: "Name of picture", required: false
			param :manual_link, String, desc: "sign image URL of user", required: false
		end
	end
	meta extra_info: {visible: true}
	def sign_contract
		@contract = @record
		current_user.update(user_type: User.user_types['client'])
		@contract.set_tenant_information(current_user)

		existing_sign = current_user.e_signs.user.active.first
		if existing_sign.present?
			@manual_link = existing_sign.picture.photo_url
		else
			@user_sign = current_user.e_signs.build(e_sign_params)
			@user_sign.default_sign(current_user, 'User', 'user')
			@user_sign.save
			@manual_link = @user_sign.picture.photo_url
		end

		client_sign = @contract.e_signs.client.active.first
		if client_sign.present?
			@flag = true
			client_sign.picture.manual_link = @manual_link
			client_sign.save
		else
			existing_sign = current_user.e_signs.user.active.first
			if existing_sign.present?
				@e_sign = @contract.e_signs.build(contract_e_sign_params)
			else
				@e_sign = @contract.e_signs.build(e_sign_params)
			end
			@e_sign.picture.manual_link = @manual_link
			@e_sign.default_sign(current_user, 'Contract', 'client')
			@e_sign.save
			@flag = false
		end
	end

	api :GET, "/v1/clients/:client_id/contracts/:contract_id/client_interfaces/send_verification_code", "Api for send code via sms or email."
	api_version "1"
	description "Dustbin Send OTP API.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :client_id, String, desc: "Client Id", required: true
	param :contract_id, String, desc: "contract Id", required: true
	param :mobile_number, String, desc: "User Mobile number. should be with country code", required: true
	meta extra_info: {visible: true}
	def send_verification_code
		@contract = @record
		params.merge!({id: @contract.slug}) if params[:contract_id].present?
		otp_service = CodeService.new(params, @contract.user_id, 'client', 'Contract_Verification', current_user.id)
		@code, @message = otp_service.send_OTP
		@sms_gateway_response = @code.present? ? @code.gateway_response.to_s.split("|") : []
	end

	api :GET, "/v1/clients/:client_id/contracts/:contract_id/client_interfaces/verify_code", "Api for verify OTP."
	api_version "1"
	description "Dustbin Verify OTP API.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :client_id, String, desc: "Client Id", required: true
	param :contract_id, String, desc: "contract Id", required: true
	param :code, String, desc: "One time password", required: true
	param :contract_status, ['approved'], desc: "Contract status set by client", required: true
	meta extra_info: {visible: true}
	def verify_code
		@contract = @record
		params.merge!({id: @contract.slug}) if params[:contract_id].present?
		code = CodeService.new(params, @contract.user_id, 'client', 'Contract_Verification', current_user.id)
		@code, @message = code.verify_otp
	end

	api :PUT, "/v1/clients/:client_id/contracts/:contract_id/client_interfaces/reject_contract", "Api for reject contract."
	api_version "1"
	description "Dustbin Reject Contract API.
	Authentication required.
	Client id required.
	Request Type :: PUT"
	param :client_id, String, desc: "Client Id", required: true
	param :contract_id, String, desc: "Contract Id", required: true
	param :contract, Hash, desc: "Contract Info" do
		param :status, ['rejected'], desc: "reject contract", required: true
		param :reason, String, desc: "Reject Reason", required: true
		param :reason_details, String, desc: "Reject Reason in Details", required: false

	end
	meta extra_info: {visible: true}
	def reject_contract
		@contract = @record
		current_user.update(user_type: User.user_types['client'])
		@contract.set_tenant_information(current_user)
		contract_updated_params = contract_params.merge!({status_recieved_date: Time.now})
		if @contract.update(contract_updated_params)
			ActivityService.new('contract.reject_contract', @contract, current_user.id,{},@contract.user_id).process

			NotificationWorker.perform_async({note_type_id: @contract.id, current_user: current_user.id, note_type: 'Contract', action: 'rejected'})

			MailerWorker.perform_async({type: 'reject_contract', current_user: @current_user.id, contract_id: @contract.id})
		end
	end

	api :GET, "/v1/clients/:client_id/contracts/:contract_id/client_interfaces/download_pdf", "Api to download contract PDF"
	api_version "1"
	description "Dustbin contract download PDF.
	Authentication required.
	Client id required.
	Request Type :: POST"
	param :client_id, String, desc: "Client id", required: true
	param :contract_id, String, desc: "Contract id", required: true
	meta extra_info: {visible: true}
	def download_pdf
		@contract = @record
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

		remote_ip = request.env["HTTP_X_FORWARDED_FOR"] && request.env["HTTP_X_FORWARDED_FOR"].split(",")[0] || request.remote_addr
		ActivityService.new('contract.download_pdf', @contract, current_user.id,{parameters: {remote_ip: remote_ip, download_time: Time.now, email: current_user.email}},@contract.user_id).process
		NotificationWorker.perform_async({note_type_id: @contract.id, current_user: current_user.id, note_type: 'Contract', action: 'download_pdf'})

		send_data pdf, filename: "#{@contract.project_name.to_s.gsub(" ", "_").downcase}.pdf", :disposition => 'attachment'
	end

	private
	def client_params
		params.require(:client).permit(:id, :business_name, :address, :pin_code, :state, :city, :country, :tax_id_type, :tax_id_number, :user_id, :slug, contacts_attributes:[:id, :name, :email, :mobile_number, :primary_contact, :_destroy])
	end

	def proposal_params
		params.require(:proposal).permit(:id, :name, :description, :start_date, :end_date, :payment_mode, :payment_term, :deposite_required, :deposite_amt, :client_id, :version, :status, :user_id, :slug, :payment_mode_start_milestone, :payment_mode_end_milestone, :payment_term_start_milestone, :payment_term_end_milestone, items_attributes:[:id, :name, :description, :cost_on, :quantity, :cost_per, :itemable_type, :itemable_id, :cost_on_start_milestone, :cost_on_end_milestone, :_destroy])
	end

	def e_sign_params
		update_photo_params(params[:e_sign][:picture_attributes])
		params.require(:e_sign).permit(:id, :authorized_person_type, :authorized_person_name, :created_by_dustbin, :sign_date, picture_attributes: [:id, :name, :photo, :_destroy])
	end

	def contract_e_sign_params
		params.require(:e_sign).permit(:id, :authorized_person_type, :authorized_person_name, :created_by_dustbin, :sign_date, picture_attributes: [:id, :name, :manual_link, :_destroy])
	end

	def contract_params
		params.require(:contract).permit(:reason, :reason_details, :status, :status_recieved_date)
	end

	def authorized_proposal_by_emails
		@client = Client.friendly.find(params[:client_id])
		primary_contact = @client.primary_contact_information
		if params[:proposal_id].present?
			record_by_user = @client.proposals.friendly.find(params[:proposal_id])
		elsif params[:contract_id].present?
			record_by_user = @client.contracts.friendly.find(params[:contract_id])
		end
		if record_by_user.authorized_emails && record_by_user.authorized_emails.include?(current_user.email)
			if (current_user.id == record_by_user.user_id || (primary_contact && primary_contact.email == current_user.email))
				@record = record_by_user
			else
				render json: {status: 'error', code: 422, message: "Your email (#{current_user.email}) doesn't have right to update proposal. Please ask contractor to make it primary.", data: []}, status: :unprocessable_entity
			end
		else
			render json: {status: 'error', code: 422, message: "Proposal is associated with (#{record_by_user.authorized_emails.join(", ")}) email address. You don't have access right now.", data: []}, status: :unprocessable_entity
		end
	end

	def set_proposal_versions
		@deposite = []
		@other = []
		@billing = []
		@proposal.proposal_versions.each do |dVersion|
			unless dVersion.object.empty?
				keys = dVersion.object.keys
				if keys.include?('deposite_amt') || keys.include?('deposite_required')
					@deposite << dVersion
				elsif keys.include?('start_date') || keys.include?('end_date') || keys.include?('payment_mode') || keys.include?('payment_term') || keys.include?('payment_mode_start_milestone') || keys.include?('payment_term_start_milestone') || keys.include?('payment_term_end_milestone') || keys.include?('payment_mode_end_milestone')
					@billing << dVersion
				else
					@other << dVersion
				end
			end
		end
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
end
