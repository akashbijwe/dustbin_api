class AddPictureIdToInvoice < ActiveRecord::Migration[6.0]
  	def change
  		add_reference :invoices, :picture, index: true
  	end
end
