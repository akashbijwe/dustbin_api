class AddTotalTaxToInvoiceAndItem < ActiveRecord::Migration[6.0]
  def change
  	add_column :invoices, :total_tax_amount, :decimal, default: 0.0, precision: 15, scale: 2
  	add_column :invoices, :amount, :decimal, default: 0.0, precision: 15, scale: 2
  	add_column :items, :total_tax_amount, :decimal, default: 0.0, precision: 15, scale: 2
  	add_column :items, :cost, :decimal, default: 0.0, precision: 15, scale: 2
  end
end
