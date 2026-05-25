class Admin::QueriesController < Admin::AdminController
	
	before_action :find_query, only: [:show, :reply, :set_status]
	before_action :set_pagination, only: [:index]

	def index
		@queries = Query.includes(:posts).order("id desc").paginate(page: @current_page, per_page: @per_page)
	end

	def show
		@query = Query.includes(:posts).find_by_id(params[:id])
		@posts = @query.posts
		if Query.statuses[@query.status] != Query.statuses[:close]
			@post = @query.posts.new
		end
	end

	def reply
		@posts = @query.posts
		@post = @query.posts.new(post_params)
		if @post.save
			MailerWorker.perform_async({type: 'reply_guest', query_id: @query.id})
			flash[:notice] = "Query Answered successfully."
			redirect_to admin_query_path(@query)
		else
			flash[:alert] = "Something went wrong."
			render :show
		end
	end

	def set_status
		@posts = @query.posts
		if @query.update_attributes(status: Query.statuses[:close])
			flash[:success] = "Query closed successfully."
			redirect_to admin_queries_path
		else
			@post = @query.posts.new
			flash[:alert] = "Something went wrong."
			redirect_to admin_query_path(@query)
		end
	end

	private
	def post_params
		params.require(:post).permit(:query_id, :user_id, :body)
	end

	def set_pagination
		@per_page = params[:per_page] || 10
		@current_page = params[:page].present? ? params[:page].to_i : 1
	end

	def find_query
		@query = Query.includes(:posts).find_by_id(params[:query_id])
	end

end
