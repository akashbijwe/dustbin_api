class Api::V1::UsersController < Api::V1::BaseController
	skip_before_action :doorkeeper_authorize!, only: [:forgot_password, :reset_password, :sign_out, :social_login, :resend_email_confirmation, :confirm_email]
	before_action :set_pagination, only: [:activities, :notifications, :set_read_unread]

	resource_description do
		short 'Dustbin User api'
		formats ['json']

		error 401, "Unauthorized"
		error 403, "Forbidden"
		error 404, "Not Found - The server has not found anything matching the Request-URI"
		error 422, "Unprocessable Identity"
		error 500, "Server crashed for some reason."
		description <<-EOS
			== API Endpoint

			The API Endpoint is:
			http://localhost:3000/api/v1/users/forgot_password

			== API Version

			Dustbin users can access various versions of API by passing the Version number in the API Endpoint.
			Please Note, Currently the only available version is v1.

			== API Client Id

			Api are available to only listed clientels. Clients have to pass their client id in the header to access any api.
			Example: curl http://localhost:3000/api/v1/users/forgot_password -H 'X-Dustbin-Client: XXXX XXXX XXXX XXXX'

			== API Authentication

			Some of the actions are users generated and require a valid access token to be passed in the header.
			Dustbin uses OAUTH2 standards to authenticate a users credential. Pass the valid access token in the header to perform these action.
			Example: curl http://localhost:3000/api/v1/users/forgot_password -H ''
			Valid Client Id is also required along with this.
		EOS
	end

	api :GET, "/v1/users", "Api to get current logged in user."
	api_version "1"
	description "Dustbin current logged in user.
	Authentication required.
	Client id required.
	Request Type :: GET"
	meta extra_info: {visible: true}
	def index
		render :json => {status: "success", code: 200, message: ["Current user"], data: [current_user]}, status: :ok
	end

	api :GET, "/v1/users/me", "Api to get current logged in user"
	api_version "1"
	description "Dustbin current logged in user.
	Authentication required.
	Client id required.
	Request Type :: GET"
	meta extra_info: { visible: true }
	def me
		@all_notifications = Notification.includes(:user).where("reciepient_email = ? or reciepient_id = ?",current_user.email, current_user.id)

		@notifications = @all_notifications.order('created_at DESC').limit(5)
		@unread_notification_count = @all_notifications.unread.count
	end


	api :POST, "/v1/users/forgot_password", "Api to get replies to a forget password."
	api_version "1"
	description "Dustbin forget password api.
	Authentication not required.
	Client id required.
	Request Type :: POST"
	param :email, String, :desc => "Email id of user", :required => true
	meta extra_info: {visible: true}
	def forgot_password
		user = User.where(["lower(email) = :value", { value: params[:email].downcase }]).first
		if user.blank?
			render json: {status: "error", code: 422, message: ["Entered email id not found"], data: []}, status: :unprocessable_entity
		elsif user.provider.blank?
			token = user.reset_password_token!
			MailerWorker.perform_async({type: 'reset_password', user_id: user.id, token: token})
			render json: {status: 'success', code: 200, message: ["Reset Password instruction has been successfully sent."], data: []}, status: :ok
		else
			render json: {status: 'error', code: 422, message: ["You have used #{user.provider} authentication to signup.Please login again using the same method."], data: []}, status: :unprocessable_entity
		end
	end


	api :POST, "/v1/users/reset_password", "Api to get replies to a reset_password."
	api_version "1"
	description "Dustbin reset_password api.
	Authentication not required.
	Client id required.
	Request Type :: POST"
	param :password, String, :desc => " New Password of user", :required => true
	param :password_confirmation, String, :desc => "Confirm Password of user", :required => true
	param :reset_password_token, String, :desc => "Password token for user", :required => true
	meta extra_info: {visible: true}
	def reset_password
		require_params = [:password, :password_confirmation, :reset_password_token]
		user = User.reset_password_by_token(params.slice(*require_params))
		if user.errors.present?
			render json: {status: 'error', code: 422, message: user.errors.messages, data: []}, status: :unprocessable_entity
		else
			MailerWorker.perform_async({type: 'change_password_notification', user_id: user.id})
			render json: {status: 'success', code: 200, message: ["Password reset successfully"], data: []}, status: :ok
		end
	end

	api :POST, "/v1/users/sign_out", "Api to sign_out users."
	api_version "1"
	description "Dustbin sign out api.
	Authentication required.
	Client id required.
	Request Type :: DELETE"
	def sign_out
		if doorkeeper_token.present? && doorkeeper_token.destroy
			render json: {status: 'success', code: 200, message: ["Signed out successfully"], data: []}, status: :ok
		else
			render json: {status: 'error', code: 422, message: ['Already Signed out',], data: []}, status: :unprocessable_entity
		end
	end

	api :POST, "/v1/users/social_login", "Api for socail sign-in."
	api_version "1"
	description "Dustbin social sign-in api.
	Authentication not required.
	Client id required.
	Request Type :: POST"
	param :provider, String, :desc => "Social sign-n provider name", :required => true
	def social_login
		client_id = request.headers['X-Dustbin-Client']
		
		session_data = {activity: 'registration', remote_ip: determine_ip, tracking_cookie: tracking_cookie, platform: get_platform, user_agent: request.user_agent}

		if params['grant_type'] == 'refresh_token'
			oauth_authens = OauthAuthentication.new(client_id, params, session_data)
			@user, @access_token, @response, activity = oauth_authens.call_google_service_refresh_token()
		else
			oauth_authens = OauthAuthentication.new(client_id, params, session_data)
			if params['provider'].to_s == 'google'
				@user, @access_token, @response, activity, @error = oauth_authens.call_google_service()
			elsif params['provider'].to_s == 'facebook'
				@user, @access_token, @response, activity, @error = oauth_authens.call_facebook_service()
			end
		end
		log_session_activity(activity, @user) if @user.present?
	end

	api :POST, "/v1/users/resend_email_confirmation", "Api for resend email confirmation."
	api_version "1"
	description "Dustbin resend email confirmation api.
	Authentication not required.
	Client id required.
	Request Type :: POST"
	param :email, String, :desc => "Email id of user", :required => true
	meta extra_info: {visible: true}
	def resend_email_confirmation
		user = User.where(["lower(email) = :value", { value: params[:email].downcase }]).first
		if user.blank?
			render json: {status: "error", code: 422, message: ["Entered email id not found"], data: []}, status: :unprocessable_entity
		elsif user.provider.blank?
			user.send_email_confirmation
			render json: {status: 'success', code: 200, message: ["Confirmation instruction has been successfully sent."], data: []}, status: :ok
		else
			render json: {status: 'error', code: 422, message: ["You have used #{user.provider} authentication to signup.Please login again using the same method."], data: []}, status: :unprocessable_entity
		end
	end

	api :POST, "/v1/users/confirm_email", "Api for resend email confirmation."
	api_version "1"
	description "Dustbin resend email confirmation api.
	Authentication not required.
	Client id required.
	Request Type :: POST"
	param :confirmation_token, String, :desc => "Confirmation token", :required => true
	meta extra_info: {visible: true}
	def confirm_email
		user = User.confirm_by_token(params[:confirmation_token])
		if user.present?
			if user.errors.present?
				render json:{status: "error", code: 422, message: [user.errors.messages]}, status: :unprocessable_entity
			else
				render json: {status: "success", code: 200, message: ["Account has been successfully confirmed. Please Login"]}, status: :ok
			end
		else
			render json:{status: "error", code: 422, message: ["User not found."], data: []}, status: :unprocessable_entity
		end
	end

	api :PUT, "/v1/users/update_user", "Api to update user data"
	api_version "1"
	description "Dustbin user data update API.
	Authentication required.
	Client id required.
	Request Type :: PUT"
	param :user, Hash, :desc => "User Info", required: true do
		param :first_name, String, desc: "First name", required: false
		param :last_name, String, desc: "Last name", required: false
		param :contact_num, String, desc: "Mobile number", required: false
		param :theme_code, String, desc: "Theme code", required: false

		param :pictures_attributes, Array, desc: "e-sign info" do
			param :id, String, desc: "Primary key of picture", required: false
			param :name, ['PROFILE','LOGO'], desc: "Name of picture", required: true
			param :status, ['active', 'inactive'], desc: 'status of picture', required: true
		end

		param :organization_attributes, Hash, desc: "Organization details" do
			param :org_type, ['solo','company'], desc: "Type of organization", required: true
			param :date_of_birth, String, desc: "Date of birth of user", required: false
			param :name, String, desc: "Name of organization", required: false
			param :address, String, desc: "Address of Organization", required: false
			param :city, String, desc: "city", required: false
			param :state, String, desc: "state", required: false
			param :country, String, desc: "Country", required: false
			param :pin_code, String, desc: "Pin code", required: false
			param :tax_id_type, ['pan', 'gst'], desc: "Type of Tax ID", required: false
			param :tax_id_number, String, desc: "Tax ID Number", required: false
		end

		param :terms_attributes, Array, desc: "User term information" do
			param :id, String, desc: "primary key of term", required: false
			param :data_html, String, desc: "HTML data of terms", required: true
			param :status, ['active', 'inactive'], desc: "Status of terms", required: true
		end
	end

	param :logo_attach_to_class, String, desc: "class name", required: false
	param :logo_attach_to_id, String, desc: 'slug of record', required: false

	meta extra_info: {visible: true}
	def update_user
		logo_ids = []
		term_ids = []
		if user_params.has_key?('pictures_attributes')
			user_params['pictures_attributes'].each do |picture|
				if picture['name'] == "LOGO" && picture['photo'].present?
					logo_ids = current_user.pictures.active.logo.pluck(:id)
				end
			end
		end

		if user_params.has_key?("terms_attributes")
			user_params['terms_attributes'].each do |term|
				if !term[:id].present? && term[:data_html].present?
					term_ids = current_user.terms.active.pluck(:id)
				end
			end
		end

		if current_user.update(user_params)
			unless logo_ids.empty?
				current_user.pictures.active.logo.where(id: logo_ids).each{|photo| photo.inactive!}
			end
			unless term_ids.empty?
				current_user.terms.active.where(id: term_ids).each {|t| t.inactive!}
			end
		end


		#common data
		@org = current_user.organization || current_user.build_organization
		@sign = current_user.e_signs.active.user.first || current_user.e_signs.build(authorized_person_type: 'user', resource_class: "User")
		@logo = current_user.pictures.active.logo.first || current_user.pictures.build(name: 'LOGO')
		@term = current_user.terms.active.first

		if params[:logo_attach_to_class].present?
			record = Object.const_get(params[:logo_attach_to_class].to_s.titleize).friendly.find(params[:logo_attach_to_id])
			record.update_column(:picture_id, @logo.id)
		end
	end

	api :PUT, "/v1/users/signature", "Api to add/update user signature data"
	api_version "1"
	description "Dustbin user data add/update API.
	Authentication required.
	Client id required.
	Request Type :: PUT"
	param :e_sign, Hash, :desc => "e-sign info", required: true do
		param :id, String, desc: "Primary key of E-Sign", required: false
		param :authorized_person_type, ['user'], desc: "Authorized person type", required: true
		param :created_by_dustbin, ['YES', 'NO'], desc: "Sign created by dustbin", required: true
		param :picture_attributes, Hash, desc: "e-sign info", required: true do
			param :id, String, desc: "Primary key of picture", required: false
			param :name, ['ESIGN'], desc: "Name of picture", required: true
		end
	end
	meta extra_info: {visible: true}
	def signature
		existing_sign = current_user.e_signs.user.first
		@e_sign = current_user.e_signs.build(e_sign_params)
		@e_sign.default_sign(current_user, 'User', 'user')
		if @e_sign.save
			if existing_sign.present?
				existing_sign.inactive!
			end
		end
		#common data
		@org = current_user.organization || current_user.build_organization
		@sign = @e_sign
		@logo = current_user.pictures.active.logo.first || current_user.pictures.build(name: 'LOGO')
		@term = current_user.terms.active.first
		render "update_user"
	end

	api :DELETE, "/v1/users/remove_signature", "Api to remove user signature"
	api_version "1"
	description "Dustbin remove user signature API.
	Authentication required.
	Client id required.
	Request Type :: DELETE"
	param :e_sign_id, String, desc: "Primary key of signature record", required: true
	meta extra_info: {visible: true}
	def remove_signature
		@picture = current_user.e_signs.active.user.find(params[:e_sign_id])
		if @picture.present?
			@picture.inactive!
			render json: {status: "success", code: 200, message: ["Signature has been successfully inactived."]}, status: :ok
		else
			render json: {status: "error", code: 422, message: ["Signature already removed"]}, status: :unprocessable_entity
		end
	end

	api :GET, "/v1/users/settings", "API to get user setting details"
	api_version "1"
	description "Dustbin user setting details API.
	Authentication required.
	Client id required.
	Request Type :: GET"
	meta extra_info: {visible: true}
	def settings
		@user = User.includes([e_signs: :picture], :pictures, :organization).find(current_user.id)

		#common data
		@org = @user.organization || @user.build_organization
		@sign = @user.e_signs.active.user.first || @user.e_signs.build(authorized_person_type: 'user', resource_class: "User")
		@logo = @user.pictures.logo.active.first || @user.pictures.build(name: 'LOGO')
		@term = current_user.terms.active.first
	end

	api :GET, "/v1/users/trash", "API to get user deleted data"
	api_version "1"
	description "Dustbin Trash API.
	Authentication required.
	Client id required.
	Request Type :: GET"
	meta extra_info: {visible: true}
	def trash
		@clients = current_user.clients.inactive_clients.order('updated_at DESC')
		@contracts = current_user.contracts.inactive_contracts.where("deleted_from = ?", 'Contract').order('updated_at DESC')
	end

	api :GET, "/v1/users/undo_from_trash", "API to undo user deleted data"
	api_version "1"
	description "Dustbin Trash undo API.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :id, String, desc: "Record slug", required: true
	param :class_name, String, desc: "Record of the class", required: true
	meta extra_info: {visible: true}
	def undo_from_trash
		begin
			object = Object.const_get(params[:class_name]).where("deleted = ?", true).friendly.find(params[:id])
			associated_models = object.class.reflect_on_all_associations.map(&:class_name)

			object_children_model = User.associated_has_many_models_hash_for_trash
			object_parent_model = User.associated_has_one_models_hash_for_trash

			associated_models.each do |asso_model_class_name|

				parent_object_found = object_parent_model[object.class.name.downcase.to_sym].to_a.include?(asso_model_class_name.downcase.to_s)

				if parent_object_found
					parent_object = object.try(asso_model_class_name.downcase.to_sym)
					if parent_object.inactive?
						render json: {status: 'error', code: 422, message: ["Not able to undo because associated #{parent_object.class.name} is in Trash."], data: []}, status: :unprocessable_entity and return
					end
				end

				if object_children_model[object.class.name.downcase.to_sym].to_a.include?(asso_model_class_name.downcase.to_s)
					associated_objects = Object.const_get(asso_model_class_name.camelcase).where("deleted_from = ? and deleted = ?", object.class.name, true)
					associated_objects.update_all(deleted: false, deleted_from: '')
				end
			end

			object.update(deleted: false, deleted_from: '')
			render json: {status: 'success', code: 200, message: ["#{object.class.name} record undo successfully."], data: [object]}, status: :ok
		rescue Exception => e
			render json: {status: 'error', code: 422, message: [e.message], data: []}, status: :unprocessable_entity
		end
	end

	api :GET, "/v1/users/activities", "API to get user activities"
	api_version "1"
	description "Dustbin user activities API.
	Authentication required.
	Client id required.
	Request Type :: GET"
	meta extra_info: {visible: true}
	def activities
		@activities = PublicActivity::Activity.where("(owner_id = ? and owner_type = ?) or (recipient_id = ? and recipient_type = ?)", current_user.id, current_user.class.name, current_user.id, current_user.class.name).order("created_at DESC").paginate(page: @current_page, per_page: @per_page)
		@total_pages = (@activities.count / @per_page.to_f).ceil
	end

	api :GET, "/v1/users/send_verification_code", "Api for send code via sms or email."
	api_version "1"
	description "Dustbin Send OTP API.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :mobile_number, String, desc: "User Mobile number. should be with country code", required: true
	meta extra_info: {visible: true}
	def send_verification_code
		otp_service = CodeService.new(params, nil, nil, 'User_Mobile_verification', current_user.id)
		@code, @message = otp_service.send_OTP
		@sms_gateway_response = @code.present? ? @code.gateway_response.to_s.split("|") : []
	end

	api :GET, "/v1/users/verify_code", "Api for verify OTP."
	api_version "1"
	description "Dustbin Verify OTP API.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :code, String, desc: "One time password", required: true
	meta extra_info: {visible: true}
	def verify_code
		code = CodeService.new(params, nil, nil, 'User_Mobile_verification', current_user.id)
		@code, @message = code.verify_otp
	end

	api :PUT, "/v1/users/update_user", "Api to update user data"
	api_version "1"
	description "Dustbin user data update API.
	Authentication required.
	Client id required.
	Request Type :: PUT"
	param :user, Hash, :desc => "User Info", required: true do
		param :current_password, String, desc: "current user password", required: true
		param :password, String, desc: "new password", required: true
		param :password_confirmation, String, desc: "confirm new password", required: true
	end
	meta extra_info: {visible: true}
	def change_password
		valid_password = current_user.valid_password?(params[:user][:current_password])
		if valid_password
			if params[:user][:password] == params[:user][:password_confirmation]
				current_user.password = params[:user][:password]
				if current_user.save
					token = current_user.reset_password_token!
					MailerWorker.perform_async({type: 'change_password_notification', user_id: current_user.id, token: token})
					render json: {status: "success", code: 200, message: ["Password changed successfully."], data: []}, status: :ok
				else
					render json: {status: 'error', code: 422, message: [current_user.errors.messages], data: []}, status: :unprocessable_entity and return
				end
			else
				render json: {status: 'error', code: 422, message: ["Password and confirm password doesn't match"], data: []}, status: :unprocessable_entity and return
			end
		else
			render json: {status: 'error', code: 422, message: ["Password is invalid."], data: []}, status: :unprocessable_entity and return
		end
	end

	api :GET, "/v1/users/notifications", "API to get user notifications"
	api_version "1"
	description "Dustbin user notifications API.
	Authentication required.
	Client id required.
	Request Type :: GET"
	meta extra_info: {visible: true}
	def notifications
		@all_notifications = Notification.where("reciepient_email = ? or reciepient_id = ?",current_user.email, current_user.id)
		if @all_notifications.pluck(:reciepient_id).include?(nil)
			@all_notifications.each do |note|	
				if !note.reciepient_id.present?
					note_user = User.find_by_email(note.reciepient_email)
					if note_user.present?
						note.reciepient_id = note_user.id
						note.save
					end
				end
			end
		end
		@notifications = current_user.notifications.order("id DESC").paginate(page: @current_page, per_page: @per_page)
		@total_pages = (@notifications.count / @per_page.to_f).ceil
	end

	api :PUT, "/v1/users/set_read_unread", "Api to set read unread notifications."
	api_version "1"
	description "Dustbin current logged in user set read unread notifications.
	Authentication required.
	Client id required.
	Request Type :: PUT"
	param :type, ["ALL"], desc: "set all notifications as read", required: false
	param :notification, Hash, :desc => "client info" do
		param :id, String, :desc => "Primary key of notifications", :required => true
		param :status, ['unread', 'read', 'trash'], :desc => "status of notifications", :required => true
	end
	meta extra_info: {visible: true}
	def set_read_unread
		notifications = current_user.notifications
		if params[:type] == "ALL"
			notifications.update_all(status: Notification.statuses[:read])
			
			@notifications = notifications.order("id DESC").paginate(page: @current_page, per_page: @per_page)
			@total_pages = (@notifications.count / @per_page.to_f).ceil
			render "notifications"
			# render json: {status: 'success', code: 200, message: ["Notification updated successfully."], data: []}, status: :ok
		else
			notification = notifications.find_by_id(params[:notification][:id])
			if notification.present?
				if notification.update(status: params[:notification][:status])
					render json: {status: 'success', code: 200, message: ["Notification updated successfully."], data: [notification]}, status: :ok
				else
					render json: {status: 'error', code: 422, message: [notification.errors.messages], data: []}, status: :unprocessable_entity	
				end
			else
				render json: {status: 'error', code: 422, message: ["Notification record not found"], data: []}, status: :unprocessable_entity
			end
		end
	end

	private
	def user_params
		update_photo_params(params[:user][:pictures_attributes])
		params.require(:user).permit(:first_name, :last_name, :contact_num, :theme_code, pictures_attributes: [:id, :name, :photo, :status, :_destroy], organization_attributes: [:id, :org_type, :date_of_birth, :name, :address, :city, :state, :country, :pin_code, :tax_id_type, :tax_id_number, :_destroy], terms_attributes:[:id, :data_html, :status, :_destroy])
	end

	def e_sign_params
		update_photo_params(params[:e_sign][:picture_attributes], false)
		params.require(:e_sign).permit(:id, :authorized_person_type, :authorized_person_name, :created_by_dustbin, :sign_date, picture_attributes: [:id, :name, :photo, :_destroy])
	end

	def update_photo_params(pictures_attributes, loopRequired=true)
		if pictures_attributes.present?
			if loopRequired
				pictures_attributes.each do |picture|
					common_photo_operation(picture)
				end
			else
				common_photo_operation(pictures_attributes)
			end
		end
	end

	def common_photo_operation(picture)
		if picture.present? && !picture['photo'].is_a?(ActionDispatch::Http::UploadedFile) && picture['photo'].present? && picture['photo']['value'].present?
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

	def set_pagination
		@per_page = params[:per_page] || 10
		@current_page = params[:page].present? ? params[:page][:number] : 1
	end
end
