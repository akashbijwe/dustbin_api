Apipie.configure do |config|
  	config.app_name                = "DustbinApi2"
  	config.api_base_url            = "http://localhost:3000/api"
	config.doc_base_url            = "/apipie"
	config.copyright = "&copy; 2019 Dustbin LLP"
	config.api_routes = Rails.application.routes
	config.translate = false
  	# where is your API defined?
  	config.api_controllers_matcher = "#{Rails.root}/app/controllers/**/*.rb"
end
