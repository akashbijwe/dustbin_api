class ApplicationController < ActionController::Base
	protect_from_forgery prepend: true

	before_action :configure_permitted_parameters, if: :devise_controller?

	def after_sign_in_path_for(resources)
		admin_portals_path
	end

	def after_sign_out_path_for(resources)
		new_user_session_path
	end

	def log_session_activity(activity, user, signup_source=nil, request_params={})
		if user.present?
			#special case from doorkeeper
			@request = request
			if request_params.present?
				@request = request_params
			end

			remote_ip = @request.env["HTTP_X_FORWARDED_FOR"] && @request.env["HTTP_X_FORWARDED_FOR"].split(",")[0] || @request.remote_addr

			if (@request.user_agent =~ /Mobile|webOS|Opera Mini/) && (@request.user_agent !~ /iPad/)
				platform = "mobilesite"
			else
				platform = "website"
			end

			session_data = {activity: activity, user: user.id, remote_ip: remote_ip, tracking_cookie: tracking_cookie, platform: platform, user_agent: @request.user_agent, signup_source: get_signup_source(signup_source)}
			SessionActivityWorker.perform_async(session_data)
		end
	end

	def determine_ip
		request.env["HTTP_X_FORWARDED_FOR"] && request.env["HTTP_X_FORWARDED_FOR"].split(",")[0] || request.remote_addr
	end

	def get_platform
		mobile_device? ? "mobilesite" : "website"
	end

	def mobile_device?
	  return (request.user_agent =~ /Mobile|webOS|Opera Mini/) && (request.user_agent !~ /iPad/)
	end

	def tracking_cookie
		return ''
	end

	def get_signup_source(signup_source)
		return signup_source.present? ? signup_source : "direct"
	end

	protected

	def configure_permitted_parameters
		added_attrs = [:email, :first_name, :last_name, :role, :contact_num]
		devise_parameter_sanitizer.permit :sign_up, keys: added_attrs
		devise_parameter_sanitizer.permit :account_update, keys: added_attrs
	end

end
