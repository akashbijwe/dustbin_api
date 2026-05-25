class RenameauthirizedpersontypeFieldTypeToIntegerInESign < ActiveRecord::Migration[5.1]
  	def change
  		change_column :e_signs, :authorized_person_type, :integer, using: 'authorized_person_type::integer'
  	end
end
