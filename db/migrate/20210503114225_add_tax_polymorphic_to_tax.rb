class AddTaxPolymorphicToTax < ActiveRecord::Migration[6.0]
  def change
  	rename_column :taxes, :invoice_id, :taxable_id
  	add_column :taxes, :taxable_type, :string, index: true
  	Tax.all.each{|tax| tax.update(taxable_type: 'Invoice')}
  end
end
