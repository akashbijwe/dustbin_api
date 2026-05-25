class Admin::UsersController < Admin::AdminController
	
	before_action :set_pagination, only: [:index]

	def index
		@users = User.order("created_at DESC").paginate(page: @current_page, per_page: @per_page)
	end

	def show
		@user = User.includes(:clients, :contracts, :session_activities, :invoices).friendly.find(params[:id])
		if @user
			@clients = @user.clients
			@contracts = @user.contracts
			@invoice_count = @user.invoices.count
			@last_session_activity = @user.session_activities.last
		else
			flash[:alert] = "User not found."
			redirect_to admin_users_path
		end
	end

	def set_role
		@user = User.includes(:clients, :contracts).friendly.find(params[:id])
		@user.update(role: params[:role])
		flash[:notice] = "#{params[:role].to_s.titleize} set successfully"
		redirect_to admin_user_path(@user.slug)
	end

	private
	def set_pagination
		@per_page = params[:per_page] || 10
		@current_page = params[:page].present? ? params[:page].to_i : 1
	end
end
