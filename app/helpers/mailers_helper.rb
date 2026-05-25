module MailersHelper

	def shorten_url(url)
		#uri = URI.parse(url)
		#if Rails.env.development?
			#uri.host = AppConfig.generic_host['host']
		#end
		#return Bitly.client.shorten(uri).short_url
		return url
	end
end
