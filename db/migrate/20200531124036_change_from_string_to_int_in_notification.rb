class ChangeFromStringToIntInNotification < ActiveRecord::Migration[6.0]
  	def change
  		change_column :notifications, :note_type_id, 'integer USING CAST(note_type_id AS integer)'
  	end
end
