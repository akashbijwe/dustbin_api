class ChangeDateFieldToTimestamp < ActiveRecord::Migration[5.1]
  	def change
  		change_column :e_signs, :sign_date, :datetime
  		change_column :contracts, :status_recieved_date, :datetime
  		change_column :codes, :verified_date, :datetime
  	end
end
