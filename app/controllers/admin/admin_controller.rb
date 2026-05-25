class Admin::AdminController < ApplicationController

	before_action :check_user_role
	before_action :authenticate_user!
	
	def check_user_role
		if current_user
	      unless current_user.admin?
	        flash[:alert] = "You dont have permission to access this tab. Please contact Administrator."
	        sign_out(current_user)
	        redirect_to new_user_session_path
	      end
	    end
	end
end