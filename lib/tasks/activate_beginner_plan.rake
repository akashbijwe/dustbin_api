namespace :activate_beginner_plan do
	task :activate => [ :environment ] do
		User.all.each_with_index do |user|
			if user.active_plan.present?
				next
			end
			p "<<< Activate Beginner for user id : #{user.id}"
			user.activate_beginner_plan!
		end
	end
end
