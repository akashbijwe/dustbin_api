class ActivityService

	def initialize(key, object, owner_id, options={}, recipient_id = nil, recipient_class=nil)
		@object = object
		@owner = User.find_by_id(owner_id)
		@activity = key
		@params = options[:parameters]

		@recipient = nil
		if recipient_class.present? && recipient_id.present?
			@recipient = Object.const_get(recipient_class).find_by_id(recipient_id)
		elsif recipient_id.present?
			@recipient = User.find_by_id(recipient_id)
		end
	end

	def process
		@object.create_activity(key: @activity, owner: @owner, parameters: @params, recipient: @recipient)
	end
end
