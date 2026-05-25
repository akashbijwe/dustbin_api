class AddNewFeildsToUser < ActiveRecord::Migration[6.0]
  	def change
  		add_column :organizations, :org_type, :integer
  		add_column :organizations, :date_of_birth, :date
  		add_column :organizations, :pan_number, :string
  		add_column :users, :theme_code, :string
  	end
end
