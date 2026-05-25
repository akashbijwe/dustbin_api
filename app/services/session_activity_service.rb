if RUBY_PLATFORM =~ /linux/
	require 'ipinfo'
else
	require 'IPinfo'
end
require 'httparty'
require 'net/http'
require 'json'

class SessionActivityService
	include HTTParty

	def initialize(options)
		@activity= options['activity']
		@user = get_user(options['user'])
		@remote_ip = options['remote_ip']
		@tracking_cookie = options['tracking_cookie']
		@platform = options['platform']
		@user_agent = options['user_agent']
		@signup_source = options['signup_source']
	end

	def process
		if @user.present?
			data = {}
			#@remote_ip = "2402:e280:3e06:12d:299e:6bf9:9c5b:ec0e"
			if Rails.env.to_s == "production"
				data = ipApi(@remote_ip)
			end
			SessionActivity.new({user_id: @user.id, login: @user.first_name, email: @user.email, activity: @activity, remote_ip: @remote_ip, signup_source: @signup_source, platform: @platform, user_agent: @user_agent, activity_time: Time.now, location: data[:location], latitude: data[:lat], longitude: data[:long], ip_response: data[:response]}).save
			#code to notify user that login attempted
			
		end
	end

	private
	def get_user(user_id)
		return User.find_by(id: user_id)
	end

	def ipInfo(remote_ip)
		begin
			handler = IPinfo::create(ENV['ipinfo_key'])
			res = handler.details(remote_ip)
			return {location: res.city.to_s+", "+res.region.to_s+", "+res.country.to_s+", "+res.timezone.to_s, lat: res.latitude.to_s, long: res.longitude.to_s, response: res.all}
		rescue Exception => e
			Rails.logger.info("Issue in IPSTACK : #{e.backtrace}")
			return {}
		end
	end

	def ipStack(remote_ip)
		begin 
			url = "http://api.ipstack.com/#{remote_ip}?access_key=#{ENV['ipstack_key']}"
			res = HTTParty.get(url)
			return {location: res["city"].to_s+", "+res['region_name'].to_s+", "+res['country_name'].to_s+", "+res['continent_name'].to_s, lat: res['latitude'].to_s, long: res['longitude'].to_s, response: res}
		rescue Exception => e
			Rails.logger.info("Issue in IPSTACK : #{e.backtrace}")
			return {}
		end
	end

	def ipApi(remote_ip)
		begin
			loc = Net::HTTP.get(URI("https://ipapi.co/#{remote_ip}/json/"))
			res = JSON.parse(loc)
			return {location: res["city"].to_s+", "+res['region'].to_s+", "+res['country_name'].to_s+", "+res['timezone'].to_s, lat: res["latitude"].to_s, long: res["longitude"].to_s, response: res}	
		rescue Exception => e
			Rails.logger.info("Issue in IPAPI : #{e.backtrace}")
			return {}
		end
		
	end

end