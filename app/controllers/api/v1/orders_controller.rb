class Api::V1::OrdersController < Api::V1::BaseController
	respond_to :json

	before_action :current_plan, only: [:plan_review]

	resource_description do
		short 'Dustbin Order api'
		formats ['json']

		error 401, "Unauthorized"
		error 403, "Forbidden"
		error 404, "Not Found - The server has not found anything matching the Request-URI"
		error 422, "Unprocessable Identity"
		error 500, "Server crashed for some reason."
		error 204, "No Content"
		description <<-EOS
			== API Endpoint

			The API Endpoint is:
			http://localhost:3000/api/v1/orders

			== API Version

			Dustbin users can access various versions of API by passing the Version number in the API Endpoint.
			Please Note, Currently the only available version is v1.

			== API Client Id

			Api are available to only listed clients. clients have to pass their client id in the header to access any api.
			Example: curl http://localhost:3000/api/v1/orders -H 'X-Dustbin-Client: XXXX XXXX XXXX XXXX'

			== API Authentication

			Some of the actions are users generated and require a valid access token to be passed in the header.
			Dustbin uses OAUTH2 standards to authenticate a users credential. Pass the valid access token in the header to perform these action.
			Example: curl http://localhost:3000/api/v1/orders -H ''
			Valid Client Id is also required along with this.
		EOS
	end


	api :GET, "/v1/orders/plan_review", "Api to get Plan details."
	api_version "1"
	description "Dustbin orders Api.
	Authentication required.
	Client id required.
	Request Type :: GET"
	param :plan_id, String, :desc => "Plan id", :required => true
	def plan_review
		
	end

	private
	def current_plan
		@plan = Plan.find_by_id(params[:plan_id])
		unless @plan.present?
			render json: {status: 'error', code: 422, message: 'Plan not found', data: []}, status: :unprocessable_entity and return
		end
	end
end
