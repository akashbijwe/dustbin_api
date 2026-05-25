source 'https://rubygems.org'

git_source(:github) do |repo_name|
  repo_name = "#{repo_name}/#{repo_name}" unless repo_name.include?("/")
  "https://github.com/#{repo_name}.git"
end

# Bundle edge Rails instead: gem 'rails', github: 'rails/rails'
gem 'rails', '~> 6.0.2', '>= 6.0.2.1'
# Use sqlite3 as the database for Active Record
#gem 'sqlite3'
# Use Puma as the app server
gem 'puma', '~> 3.7'
# Use SCSS for stylesheets
gem 'sass-rails', '~> 5.0'
# Use Uglifier as compressor for JavaScript assets
gem 'uglifier', '>= 1.3.0'
# See https://github.com/rails/execjs#readme for more supported runtimes
# gem 'therubyracer', platforms: :ruby

# Use CoffeeScript for .coffee assets and views
gem 'coffee-rails', '~> 5.0.0'
# Turbolinks makes navigating your web application faster. Read more: https://github.com/turbolinks/turbolinks
gem 'turbolinks', '~> 5'
# Build JSON APIs with ease. Read more: https://github.com/rails/jbuilder
gem 'jbuilder', github: 'rails/jbuilder', branch: 'master'
# Use Redis adapter to run Action Cable in production
#gem 'redis', '~> 4.0'
# Use ActiveModel has_secure_password
# gem 'bcrypt', '~> 3.1.7'

# Use Capistrano for deployment
# gem 'capistrano-rails', group: :development

gem 'bootsnap', '>= 1.4.2', require: false
gem 'pg'
gem 'devise'
gem "devise-async"
gem 'figaro'
gem 'doorkeeper'
gem 'apipie-rails'
gem 'omniauth-google-oauth2'
gem 'httparty'
gem 'omniauth-facebook'
gem 'rack-cors'
gem 'carrierwave', '~> 2.1.0'
gem 'cloudinary', '~> 1.11', '>= 1.11.1'
gem 'twitter-bootstrap-rails'
gem 'jquery-rails'
gem "font-awesome-rails"
gem 'amoeba'
gem 'will_paginate'
gem 'will_paginate-bootstrap'
gem 'pagy'
gem 'pager_api'
gem 'sidekiq'
gem "sidekiq-status"
gem 'redis', '~> 4.0'
gem 'redis-namespace'
gem 'redis-rails'
gem 'redis-rack-cache'
gem 'sinatra', '>= 1.3.0', :require => nil
gem 'friendly_id', '~> 5.2.4'
gem 'carrierwave-base64', '~> 2.8'
gem 'bitly', '~> 0.10.4'
gem "nested_form"
gem 'rack', git: 'https://github.com/Vicky099/rack.git'
#gem 'rack', '~> 2.0', '>= 2.0.8'
gem 'gupshup', git: "https://github.com/Vicky099/gupshup.git"
gem 'public_activity'
gem 'dalli'
gem 'searchkick'
gem 'webpacker', '~> 4.0'
gem 'mimemagic', github: 'mimemagicrb/mimemagic', ref: '01f92d86d15d85cfd0f20dabd025dcbd36a8a60f'

# Use unicorn as the app server
gem 'unicorn'

# Deploy with Mina
gem 'mina'
gem 'mina-multistage', require: false
gem 'mina-unicorn', :require => false

gem 'wicked_pdf'
gem 'wkhtmltopdf-binary'

gem "roo", "~> 2.8.0"

#error reporting
gem 'newrelic_rpm'
gem "newrelic-infinite_tracing"


gem 'IPinfo'


group :development, :test do
  # Call 'byebug' anywhere in the code to stop execution and get a debugger console
  gem 'byebug', platforms: [:mri, :mingw, :x64_mingw]
  # Adds support for Capybara system testing and selenium driver
  gem 'capybara', '>= 2.15'
  gem 'selenium-webdriver'
end

group :development do
  # Access an IRB console on exception pages or by using <%= console %> anywhere in the code.
  gem 'web-console', '>= 3.3.0'
  gem 'listen', '>= 3.0.5', '< 3.2'
  # Spring speeds up development by keeping your application running in the background. Read more: https://github.com/rails/spring
  gem 'spring'
  gem 'spring-watcher-listen', '~> 2.0.0'
  gem 'rack-mini-profiler'
  gem "pry"
end

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem 'tzinfo-data', platforms: [:mingw, :mswin, :x64_mingw, :jruby]
