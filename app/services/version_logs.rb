class VersionLogs

	def initialize(record, user_id)
		@record = record
		@current_user = User.find(user_id)
		@proposal_changed, @item_changed, @picture_changed = can_we_start_process
	end

	def process
		if @item_changed || @picture_changed || @proposal_changed
			proposal_version_record = @record.proposal_versions.create(version: (@record.version + 0.1), user_id: @current_user.id, object: old_attributes(@record), object_changes: new_attributes(@record))
			@record.items.each do |item|
				if item.saved_changes?
					proposal_version_record.item_versions.create(version: (@record.version + 0.1), user_id: @current_user.id, item_id: item.id, object: old_attributes(item), object_changes: new_attributes(item))
				end
			end
			@record.pictures.each do |picture|
				if picture.saved_changes?
					proposal_version_record.picture_versions.create(version: (@record.version + 0.1), user_id: @current_user.id, picture_id: picture.id, object: old_attributes(picture), object_changes: new_attributes(picture))
				end
			end
			@record.update_column(:version, @record.version + 0.1)
		end
	end

	def new_attributes(record)
		(record.saved_changes || {}).inject({}.with_indifferent_access) do |attrs, (attr, values)|
			attrs[attr] = values.is_a?(Array) ? values.last : values
			attrs
		end
	end

	def old_attributes(record)
		(record.saved_changes || {}).inject({}.with_indifferent_access) do |attrs, (attr, values)|
			attrs[attr] = Array(values).first
			attrs
		end
	end

	def can_we_start_process
		item_changed = false
		picture_changed = false
		@record.items.each do |item|
			if item.saved_changes?
				item_changed = true
				break
			end
		end
		@record.pictures.each do |picture|
			if picture.saved_changes?
				picture_changed = true
				break
			end
		end
		proposal_changed = @record.saved_changes?
		return proposal_changed, item_changed, picture_changed
	end
end
