class CreateSessionActivities < ActiveRecord::Migration[6.0]
  	def change
    	create_table :session_activities do |t|
    		t.string :activity
    		t.text :remote_ip, index: true
    		t.references :user, index: true
    		t.string :login
    		t.datetime :activity_time
    		t.string :platform
    		t.text :signup_source
    		t.string :user_agent
    		t.text  :tracking_cookie
    		t.string :email, index: true
      		t.timestamps
    	end
  	end
end
