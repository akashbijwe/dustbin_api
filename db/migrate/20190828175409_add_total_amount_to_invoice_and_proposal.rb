class AddTotalAmountToInvoiceAndProposal < ActiveRecord::Migration[5.1]
	def change
		add_column :proposals, :total_amount, :decimal, default: 0.0
		add_column :invoices, :total_amount, :decimal, default: 0.0
	end
end
