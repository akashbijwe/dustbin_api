class CustomMailerJob < ApplicationJob
  queue_as :custom_mail

  def perform(*args)
	# Do something later
	data = Roo::Spreadsheet.open("invite.xlsx")
	headers = data.row(1) # get header row
	data.each_with_index do |row, idx|
		next if idx == 0 # skip header
		# create hash from headers and cells
		user_data = Hash[[headers, row].transpose]
		unless user_data[args[0]].present?
			puts "Email stopped !!"
			break 
		end	
		CustomMailer.send_invitations(user_data[args[0]]).deliver!
		puts "#{idx}. Mail sent : #{user_data[args[0]]} !!"
	end
  end
end
