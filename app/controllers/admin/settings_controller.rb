class Admin::SettingsController < Admin::AdminController
	before_action :current_user_rule, only: [:edit, :update, :destroy]
	before_action :set_pagination, only: [:index]

	def index
		@rules = Rule.includes(:sub_rules).order("sort_order ASC").paginate(page: @current_page, per_page: @per_page)
	end

	def new
		@rule = Rule.new
		@sub_rule = @rule.sub_rules.new
	end

	def create
		@rule = current_user.rules.new(setting_params)
		if @rule.save
			flash[:success] = "Setting created successfully."
			redirect_to admin_settings_path
		else
			render :new
			flash[:alert] = 'Something went wrong.'
		end
	end

	def show
		@rule = Rule.find_by_id(params[:id])
		unless @rule
			flash[:alert] = "No Rule found"
			redirect_to admin_settings_path
		end
	end

	def edit

	end

	def update
		if @rule.update(setting_params)
			flash[:success] = "Rule updated successfully"
			redirect_to admin_settings_path
		else
			flash[:alert] = "Something went wrong"
			render :edit
		end
	end

	def destroy
		if @rule.destroy
			flash[:success] = "Rule removed successfully"
			redirect_to admin_settings_path
		else
			flash[:alert] = "Something went wrong"
			redirect_to admin_settings_path
		end
	end

	def auto_upload
		file = File.read('./rule.json')
		data_hash = JSON.parse(file)

		if data_hash['rule']
			data_hash['rule'].each do |json_record|
				existing_rule = Rule.find_by(key: json_record['key'])
				if existing_rule.present?
					if json_record["sub_rules_attributes"]
						json_record["sub_rules_attributes"].map { |s_rule|
							existing_sub_rule = SubRule.find_by(key: s_rule['key'])	
							
							if existing_sub_rule.present?
								s_rule['rule_id'] = existing_rule.id
								s_rule['id'] = existing_sub_rule.id
							end
						}
					end
					existing_rule.update(json_record)
				else
					json_record['user_id'] = current_user.id
					rule = current_user.rules.new(json_record)
					rule.save
				end
			end
		end

		flash["notice"] = "Processing finished."
		redirect_to admin_settings_path
	end

	private
	def setting_params
		params.require(:rule).permit(:for_class, :key, :text, :input_values, :selected, :input_type, :sort_order, sub_rules_attributes: [:id, :key, :key_types, :default_key_type, :text, :input_values, :selected, :input_type, :_destroy])
	end

	def current_user_rule
		@rule = current_user.rules.find_by_id(params[:id])
		if @rule
			@sub_rules = @rule.sub_rules
		else @rule
			flash[:alert] = "You don't have access to update this rule"
			redirect_to admin_settings_path
		end
	end

	def set_pagination
		@per_page = params[:per_page] || 10
		@current_page = params[:page].present? ? params[:page].to_i : 1
	end
end
