class AddExtraFieldsToInvoice < ActiveRecord::Migration[6.0]
  	def change
  		add_column :invoices, :paid_amt, :decimal, default: 0, precision: 15, scale: 2
  		add_column :invoices, :unpaid_amt, :decimal, default: 0, precision: 15, scale: 2
  		add_column :invoices, :discount_type, :integer
  		add_column :invoices, :discount_amt, :decimal, default: 0, precision: 15, scale: 2
  		add_column :invoices, :note, :text
  		add_column :invoices, :issue_date, :datetime
  		add_column :invoices, :status, :integer, default: 0
  		add_column :invoices, :current_visited_tab, :integer, default: 0
      add_column :invoices, :invoice_num, :string, index: true
  	end
end
