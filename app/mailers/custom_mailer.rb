class CustomMailer < ActionMailer::Base
	helper MailersHelper
	default from: "Dustbin.work <noreply@dustbin.work>"

	def send_invitations(email)
		mail(to: email, subject: "Invitation for dustbin.work’s exclusive beta launch!! 🥳🎉")
	end
end