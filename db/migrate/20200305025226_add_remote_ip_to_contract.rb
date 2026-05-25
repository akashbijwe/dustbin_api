class AddRemoteIpToContract < ActiveRecord::Migration[6.0]
  	def change
  		add_column :contracts, :remote_ip, :string
  	end
end
