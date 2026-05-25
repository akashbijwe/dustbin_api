module ApplicationHelper

	def get_object(model, id)
		object = nil
		begin
			class_object = Object.const_get(model)
		rescue
		end
		if class_object.present?
			object = class_object.find_by_id(id)
		end
		return object
	end

	def action_name(action)
		return action.to_s.split(".")[1]
	end

	def text_for(object)
		text = ""
		if object.present?
			if object.class.name == "Client"
				text = object.business_name
			elsif object.class.name == "Contract"
				text = object.project_name
			elsif object.class.name == "User"
				text = object.full_name
			end
		end
		return text
	end

	def get_short_name(text, size=2)
		text_arr = text.split(" ")
		if text_arr.empty?
			final_text = "DW"
		else
			if text_arr.size >= 2
				final_text = text_arr[0][0].to_s+text_arr[1][0].to_s
			else
				final_text = text_arr[0][0].to_s+text_arr[0][1].to_s
			end
		end
		return final_text.upcase
	end

	def find_object(note)
		return Object.const_get(note.note_type.to_s).find_by_id(note.note_type_id)
	end

	def convert_sign_to_base64(url)
		return Base64.encode64(open(url){|io| io.read})
	end
end
