class RenameAndAddNewDateFieldsToProposalAndItem < ActiveRecord::Migration[5.1]
  	def change
  		rename_column :proposals, :payment_term_milestone, :payment_term_start_milestone
  		add_column :proposals, :payment_term_end_milestone, :date
  		rename_column :proposals, :payment_mode_milestone, :payment_mode_start_milestone
  		add_column :proposals, :payment_mode_end_milestone, :date
  		rename_column :items, :cost_on_milestone, :cost_on_start_milestone
  		add_column :items, :cost_on_end_milestone, :date
  	end
end
