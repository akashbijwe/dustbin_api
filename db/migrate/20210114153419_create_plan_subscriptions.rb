class CreatePlanSubscriptions < ActiveRecord::Migration[6.0]
	def change
  	create_table :plan_subscriptions do |t|
  		t.references :user, index: true
  		t.references :plan, index: true
  		t.references :order, index: true
  		t.decimal :amount, precision: 15, scale: 2, default: 0
  		t.datetime :start_date, index: true
  		t.datetime :end_date, index: true
  		t.integer :status, index: true
    	t.timestamps
  	end
	end
end
