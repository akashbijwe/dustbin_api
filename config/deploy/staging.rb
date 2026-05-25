set :domain, '172.105.60.39'
set :deploy_to, '/home/dustbin_prod/apps/staging/dustbin_api'
set :repository,'git@github.com:Vicky099/DustBin_api_v2.git'
set :branch, 'staging'
set :user, 'dustbin_prod'
set :rails_env, 'staging'


set :unicorn_env, 'staging'
set :rack_env, 'staging'

set :forward_agent, true
set :ssh_options, '-A'