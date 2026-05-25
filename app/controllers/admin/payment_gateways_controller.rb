class Admin::PaymentGatewaysController < Admin::AdminController

	before_action :set_pagination, only: [:index]
	before_action :current_gateway, only: [:show, :edit, :update, :destroy]

	def index
		@gateways = PaymentGateway.order("id DESC").paginate(page: @current_page, per_page: @per_page)
	end

	def new
		@gateway = PaymentGateway.new
	end

	def create
		@gateway = PaymentGateway.new(gateways_params)
		if @gateway.save
			flash[:notice] = "Payment Gateway added successfully."
			redirect_to admin_payment_gateways_path
		else
			flash[:alert] = "Something went wrong"
			render :new
		end
	end

	def show
	end

	def edit
	end

	def update
		if @gateway.update(gateways_params)
			flash[:notice] = "Payment Gateway updated successfully."
			redirect_to admin_payment_gateways_path
		else
			flash[:alert] = "Something went wrong"
			render :edit
		end
	end

	def destroy
		if @gateway.destroy
			flash[:notice] = "Payment Gateway updated successfully."
			redirect_to admin_payment_gateways_path
		else
			flash[:alert] = "Something went wrong"
			redirect_to admin_payment_gateways_path
		end
	end

	private
	def gateways_params
		params.require(:payment_gateway).permit(:name, :status)
	end

	def current_gateway
		@gateway = PaymentGateway.find_by_id(params[:id])
	end

	def set_pagination
		@per_page = params[:per_page] || 10
		@current_page = params[:page].present? ? params[:page].to_i : 1
	end
end
