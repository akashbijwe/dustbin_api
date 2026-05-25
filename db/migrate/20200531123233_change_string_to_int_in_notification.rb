class ChangeStringToIntInNotification < ActiveRecord::Migration[6.0]
  	def change
  		change_column :notifications, :actor_id, 'integer USING CAST(actor_id AS integer)'
  		change_column :notifications, :reciepient_id, 'integer USING CAST(reciepient_id AS integer)'
  	end
end
