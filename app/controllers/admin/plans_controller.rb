class Admin::PlansController < Admin::AdminController
	
	before_action :set_pagination, only: [:index]
	before_action :current_plan, only: [:show, :edit, :update, :destroy]

	def index
		@plans = Plan.order('id ASC').paginate(page: @current_page, per_page: @per_page)
	end

	def new
		@plan = Plan.new
	end

	def create
		@plan = Plan.new(plan_params)
		if @plan.save
			flash[:notice] = "Plan Added successfully"
			redirect_to admin_plans_path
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
		if @plan.update(plan_params)
			flash[:notice] = "Plan Updated successfully"
			redirect_to admin_plans_path
		else
			flash[:alert] = "Something went wrong"
			render :edit
		end
	end

	def destroy
		if @plan.destroy
			flash[:notice] = "Plan deleted successfully"
			redirect_to admin_plans_path
		end
	end


	private
	def plan_params
		params.require(:plan).permit(:name, :pack_type, :price_unit, :price, :contract_count, :expiry, :expiry_unit)
	end

	def set_pagination
		@per_page = params[:per_page] || 10
		@current_page = params[:page].present? ? params[:page].to_i : 1
	end

	def current_plan
		@plan = Plan.find_by_id(params[:id])
	end
end
