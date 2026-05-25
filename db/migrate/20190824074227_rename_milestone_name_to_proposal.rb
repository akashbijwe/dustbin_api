class RenameMilestoneNameToProposal < ActiveRecord::Migration[5.1]
  	def change
  		rename_column :proposals, :milestone_date, :payment_mode_milestone
  		add_column :proposals, :payment_term_milestone, :date
  		add_column :items, :cost_on_milestone, :date
  	end
end
