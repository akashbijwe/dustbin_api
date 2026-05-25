class AddLocationToSessionActivity < ActiveRecord::Migration[6.0]
  def change
  	add_column :session_activities, :location, :text
  	add_column :session_activities, :latitude, :text
  	add_column :session_activities, :longitude, :text
  end
end
