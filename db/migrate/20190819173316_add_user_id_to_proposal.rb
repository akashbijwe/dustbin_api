class AddUserIdToProposal < ActiveRecord::Migration[5.1]
  def change
  	add_reference :proposals, :user, index: true
  end
end
