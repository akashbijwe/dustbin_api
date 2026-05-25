class AddVerifiedDateToCode < ActiveRecord::Migration[5.1]
  	def change
  		add_column :codes, :verified_date, :date
  	end
end
