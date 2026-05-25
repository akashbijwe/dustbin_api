module ContractsHelper

	def get_rule(key, relation=nil)
		if relation == 'parent'
			rule = Rule.find_by("key = ?", key)
		elsif relation == 'child'
			rule = SubRule.find_by("key = ?", key)
		end
	end
end
