namespace :manual_mail do
	task :invitation, [:slot] => [ :environment ] do |t, args|
		CustomMailerJob.perform_later(args[:slot])
	end
end
