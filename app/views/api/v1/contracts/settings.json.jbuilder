if @settings.present?
	json.status "success"
	json.code 200
	json.message "Settings found"
	json.data do
		json.id @contract.id
		json.terms_by @contract.terms_by
		json.start_date @contract.start_date
		json.end_date @contract.end_date
		
		json.settings @settings.order('id asc') do |setting|
			json.id setting.id
			json.contract_id setting.contract_id
			json.contract_slug setting.contract.slug
			json.key setting.key

			rule = get_rule(setting.key, 'parent')
			json.text rule.present? ? rule.text : ''

			if rule.present?
				json.view_text setting.value.to_s.split('"')[1] ? setting.value.to_s.split('"')[1] : setting.value
			else
				json.view_text ""
			end
			json.key_types setting.key_types
			json.default_key_type setting.default_key_type
			json.value setting.value

			json.details do
				data_arr = rule.input_values.present? ? rule.input_values.split(",") : []
				json.input data_arr do |val|
					json.data val
					json.selected val == setting.value
				end
				json.input_type setting.input_type
			end

			#child
			sub_rule = get_rule(setting.key1, 'child')
			if sub_rule.present?
				json.sub_setting do
					json.key1 setting.key1
					text_of_sub_rule = sub_rule.text.to_s.split("|")
					json.text1 text_of_sub_rule[0]
					json.note text_of_sub_rule[1]
					json.key1_types1 setting.key1_types1
					json.default_key_type1 setting.default_key_type1
					json.value1 setting.value1.to_s
					json.input_type1 setting.input_type1

					json.details1 do
						data_arr1 = sub_rule.input_values.present? ? sub_rule.input_values.split(",") : []
						data_arr1.each do |val|
							json.data val
							json.selected val == setting.value1
						end
						json.input_type1 setting.input_type1
					end
				end
			end
		end

		if @term.present?
			json.term do
				json.id @term.id
				json.data_html @term.data_html
				json.status @term.status
			end
		end
	end
else
	json.status "error"
	json.code 204
	json.message "You dont have settings yet."
	json.data []
end
