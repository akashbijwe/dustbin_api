require 'uri'
require 'net/http'

class SmsWorker
	include Sidekiq::Worker
	include Sidekiq::Status::Worker
	sidekiq_options queue: :sms, retry: true, backtrace: true

	def perform(data={})
		code = Code.find_by_id(data['code_id'])
		if code.medium == 'mobile'
			if ENV['provider'] == "GUPSHUP"
				send_sms_to_recipient_number_via_gupshup(code)
			elsif ENV['provider'] == "FAST2SMS"
				send_sms_to_recipient_number_via_fast2sms(code)
			end
		end
	end

	def send_sms_to_recipient_number_via_gupshup(code)
		gup = Gupshup::Enterprise.new(userid: ENV['gupshup_user_id'], password: ENV['gupshup_password'], mask: ENV['gupshup_mask'])
		response = gup.send_text_message(msg: code.message, send_to: code.mobile_number)
		code.update(gateway_response: response[1])
	end

	def send_sms_to_recipient_number_via_fast2sms(code)
		if Rails.env.to_s == "production"
			url = URI(ENV['FAST2SMSURL'])
			http = Net::HTTP.new(url.host, url.port)
			http.use_ssl = true
			http.verify_mode = OpenSSL::SSL::VERIFY_NONE
			request = Net::HTTP::Post.new(url)
			request["authorization"] = ENV['FAST2SMSAPIKEY']
			request["cache-control"] = 'no-cache'
			request["content-type"] = 'application/x-www-form-urlencoded'
			request.body = "sender_id=FSTSMS&language=english&route=qt&numbers=#{code.mobile_number}&message=31311&variables={#BB#}&variables_values=#{code.otp}"
			response = http.request(request)
			code.update(gateway_response: response.read_body)
		end
	end

end
