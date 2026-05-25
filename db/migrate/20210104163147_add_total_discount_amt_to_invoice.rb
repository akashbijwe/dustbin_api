class AddTotalDiscountAmtToInvoice < ActiveRecord::Migration[6.0]
  	def change
  		add_column :invoices, :total_discount_amt, :decimal, default: 0, precision: 15, scale: 2
  	end
end
