class CreatePosts < ActiveRecord::Migration[6.0]
	def change
		create_table :posts do |t|
			t.references :query, index: true
			t.references :user, index: true
			t.text :body
			t.timestamps
		end
	end
end
