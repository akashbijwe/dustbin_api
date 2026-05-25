set :domain, '172.105.60.39'
set :deploy_to, '/home/dustbin_prod/apps/dustbin_api'
set :repository,'git@github.com:Vicky099/DustBin_api_v2.git'
set :branch, 'master'
set :user, 'dustbin_prod'
set :rails_env, 'production'


set :unicorn_env, 'production'
set :rack_env, 'production'

set :forward_agent, true
set :ssh_options, '-A'