class ChangePaymentModeAndTermTypeInProposal < ActiveRecord::Migration[5.1]
  	def change
  		change_column :proposals, :payment_term, :integer, using: 'payment_term::integer'
  		change_column :proposals, :payment_mode, :integer, using: 'payment_mode::integer'
  		change_column :proposals, :status, :integer, using: 'status::integer'
  		add_column :proposals, :milestone_date, :date
  	end
end
