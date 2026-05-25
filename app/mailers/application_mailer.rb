class ApplicationMailer < ActionMailer::Base
  default from: 'Dustbin.work <noreply@dustbin.work>'
  layout 'mailer'
  helper MailersHelper

end
