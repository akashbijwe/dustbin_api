class SetDefaultValuePrimaryContactToContact < ActiveRecord::Migration[5.1]
	def change
		change_column_default :contacts, :primary_contact, "NO"
	end
end
