class AddIpResponseToSessionActivity < ActiveRecord::Migration[6.0]
  def change
  	add_column :session_activities, :ip_response, :text
  end
end
