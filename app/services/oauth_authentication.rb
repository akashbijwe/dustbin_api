require 'httparty'
require 'json'
class OauthAuthentication
	include HTTParty
	def initialize(client_id, params, request)
		@email = params['email']
		@uid = params['id']
		@idToken = params['idToken']
		@image = params['image']
		@name = params['name']
		@provider = params['provider']
		@token = params['token']
		@client_id = client_id
		@refresh_token = params['refresh_token']
		@activity = ''
		@error = nil
		@request = request
	end

	def call_google_service
		user_exist = User.find_by_email(@email)
		if user_exist.present? && user_exist.provider != "google_oauth2"
			@error = "Your email id is not registered for Google Sign-In. Please use different method to sign-In in Distbin.work"
			return nil, nil, '', @activity, @error
		else
			url = ENV['GOOGLE_API']+"?id_token=#{@idToken}"
			response = HTTParty.get(url)
			if !response['error_description'].present?
				user = google_create_user_session(response)
				access_token = create_oauth_tokens(user)
				after_signup_activity(user) if user.present?
				return user, access_token, {}, @activity, @error
			else
				return nil, nil, response, @activity, @error
			end
		end
	end

	def google_create_user_session(response)
		users = User.where(provider: 'google_oauth2', uid: @uid)
		@activity = users.present? ? 'login' : 'registration'
		users.first_or_create do |user|
			user.email = @email
			user.provider = 'google_oauth2'
			user.uid = @uid
			user.password = Devise.friendly_token[0,20]
			user.first_name = response['given_name']
			user.last_name = response['family_name']
			user.token = @token
			user.refresh_token = @refresh_token if @refresh_token.present?
			user.expires = true
			user.expires_at = response['exp']
			user.skip_confirmation! unless user.confirmed?
			user.save
			return user
		end
	end

	def create_oauth_tokens(user)
		app = Doorkeeper::Application.find_by(uid: @client_id)
		access_token = Doorkeeper::AccessToken.create!(application_id: app.id, resource_owner_id:  user.id , use_refresh_token: true, expires_in: Doorkeeper.configuration.access_token_expires_in)
		return access_token
	end

	def call_google_service_refresh_token
		data = {
			:client_id => ENV['GOOGLE_CLIENT_ID'],
			:client_secret => ENV['GOOGLE_CLIENT_SECRET'],
			:refresh_token => @refresh_token,
			:grant_type => "refresh_token"
		}

		response = HTTParty.post('https://accounts.google.com/o/oauth2/token', body: data.to_json, headers: {'Content-Type' => 'application/json' })
		if response["access_token"].present?
			# Save your token
		else
			return nil, nil, response, @activity, @error
		end
	end

	def call_facebook_service
		user_exist = User.find_by_email(@email)
		if user_exist.present? && user_exist.provider != "facebook"
			@error = "Your email id is not registered for Facebook Sign-In. Please use different method to sign-In in Distbin.work"
			return nil, nil, '', @activity, @error
		else
			url = ENV['FB_API']+"?access_token=#{@token}"
			response = HTTParty.get(url).parsed_response
			if !response['error'].present?
				user = fb_create_user_session(response)
				access_token = fb_create_oauth_tokens(user)
				after_signup_activity(user) if user.present?
				return user, access_token, response, @activity, @error
			else
				return nil, nil, response, @activity, response['error']['message']
			end
		end
	end

	def fb_create_user_session(response)
		users = User.where(provider: 'facebook', uid: @uid)
		@activity = users.present? ? 'login' : 'registration'
		users.first_or_create do |user|
			user.email = @email
			user.provider = 'facebook'
			user.uid = @uid
			user.password = Devise.friendly_token[0,20]
			user.first_name = @name
			user.token = @token
			user.refresh_token = @refresh_token if @refresh_token.present?
			user.expires = true
			user.expires_at = response['exp']
			user.skip_confirmation! unless user.confirmed?
			user.save
			return user
		end
	end

	def fb_create_oauth_tokens(user)
		app = Doorkeeper::Application.find_by(uid: @client_id)
		access_token = Doorkeeper::AccessToken.create!(application_id: app.id, resource_owner_id:  user.id , use_refresh_token: true, expires_in: Doorkeeper.configuration.access_token_expires_in)
		return access_token
	end

	def after_signup_activity(user)
		@request.merge!(user: user.id, signup_source: user.provider)
		SessionActivityWorker.perform_async(@request)
		PlanSubscriptionWorker.perform_async({type: 'signup', current_user_id: user.id})
		#Notify-admin-that-new-user-signup-with-details
		MailerWorker.perform_async({type: 'new_signup_notify_admin', current_user_id: user.id})
	end
end
