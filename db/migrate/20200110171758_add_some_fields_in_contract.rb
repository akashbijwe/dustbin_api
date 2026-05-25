class AddSomeFieldsInContract < ActiveRecord::Migration[5.1]
  	def change
  		add_column :contracts, :status_recieved_date, :date
  	end
end
