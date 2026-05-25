require 'sidekiq/web'
Rails.application.routes.draw do
  	apipie
  	use_doorkeeper
  	
  	# Allow authenticated user to access sidekiq
  	authenticate :user, lambda{|u| u.admin?} do
  		mount Sidekiq::Web => '/sidekiq'
  	end

  	devise_for :users, skip: [:omniauth_callbacks] do
  	end
  	# For details on the DSL available within this file, see http://guides.rubyonrails.org/routing.html
  	devise_scope :user do
		root to: "devise/sessions#new"
		get 'login', to: 'devise/sessions#new'
		delete 'logout', to: 'devise/sessions#destroy'
  	end

  	get '/oauth/applications(.:format)', to: 'doorkeeper/applications#index'

	scope module: :api, defaults: { format: :json }, path: 'api' do
		scope module: :v1, path: 'v1' do
			devise_for :users, skip: [:sessions], controllers: {
				registrations: 'api/v1/registrations',
				omniauth_callbacks: 'api/v1/omniauth_callbacks'
			}
		end
	end

	#Admin Panel routes
  namespace :admin do
		resources :portals do
			collection do

			end
		end

		resources :settings do
			collection do
				get :auto_upload
			end
		end

		resources :queries do
			post :reply
			put :set_status
		end

		resources :users do
			member do 
				put :set_role
			end
		end

		resources :plans do
			
		end

		resources :payment_gateways do
			
		end
	end

	#API routes
	namespace :api, constraints: { format: 'json' } do
		namespace :v1 do
			resources :users do
				collection do
					post :forgot_password
					put :reset_password
					delete :sign_out
					post :social_login
					get :me
					post :resend_email_confirmation
					post :confirm_email
					put :update_user
					get :settings
					put :signature
					delete :remove_signature
					get :trash
					put :undo_from_trash
					get :activities
					get :send_verification_code
					get :verify_code
					put :change_password
					put :terms
					put :set_read_unread
					get :notifications
				end
			end

			resources :clients do
				resources :proposals do
					member do
						post :send_proposal
						get :versions
						get :dup_proposal
					end
					resources :client_interfaces, except: [:index, :new, :create, :show, :edit, :update, :destroy] do
						collection do
							put :set_status
							get :edit_proposal
							put :update_proposal
							post :send_negotiation
						end
					end

				end

				collection do
					get :selection
				end

				member do
					get :dup_client
					get :client_projects
					get :invoices
					get :tasks
				end

				resources :contracts do
					collection do
					end

					member do
						get :settings
						put :update_settings
						get :send_verification_code
						get :verify_code
						post :send_contract
						post :sign_contract
						get :remind
						get	:download_pdf
					end

					resources :client_interfaces, except: [:index, :new, :create, :show, :edit, :update, :destroy] do
						collection do
							post :sign_contract
							get :send_verification_code
							get :verify_code
							put :reject_contract
							get :download_pdf
						end
					end
				end
			end

			resources :proposals, except: [:index, :new, :create, :show, :edit, :update, :destroy] do
				collection do
					get :user_proposals
				end
			end

			resources :contracts, except: [:index, :new, :create, :show, :edit, :update, :destroy] do
				collection do
					get :user_contracts
				end
			end

			resources :invoices do
				collection do

				end

				member do
					get :dup_invoice
					get :review
					post :send_invoice
					get :download_pdf
				end
			end

			resources :non_auths, except: [:index, :new, :create, :show, :edit, :update, :destroy] do
				collection do
					get :proposal_details
					get :contract_details
					post :contact_us
					get :plans
					get :get_invoice
				end
			end

			resources :orders do
				collection do
					get :plan_review
				end
			end
		end
	end
end
