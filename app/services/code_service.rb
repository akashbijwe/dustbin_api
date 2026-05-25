class CodeService

	def initialize(params, object_user_id, type=nil, otp_for="Contract_Verification", current_user)
		@params = params
		@mobile_number = params['mobile_number']
		@email = params['email']
		@otp = params['code']
		
		@current_user = User.find_by_id(current_user)
		@otp_class_record = nil

		@is_unique = check_mobile_number_uniqueness
		if @is_unique
			if otp_for == "Contract_Verification"
				@contract_user = User.find_by_id(object_user_id)
				@client = @contract_user.clients.active_clients.friendly.find(params['client_id'])
				@contract = @client.contracts.active_contracts.friendly.find(params['id'])

				if type.to_s == 'client'
					@otp_class_record = @contract.client_sign
				elsif type.to_s == 'contractor'
					@otp_class_record = @contract.contractor_sign
				end
			elsif otp_for == "User_Mobile_verification"
				@otp_class_record = @current_user
			end

			if @otp.present? && @otp_class_record.present?
				@code = @otp_class_record.codes.sent.first || @otp_class_record.codes.wrong_input.first
			end
		end
	end

	def send_OTP
		if @is_unique
			if @otp_class_record
				#check old sent status OTP for contract and set it to rejected.
				sent_codes = @otp_class_record.codes.sent
				sent_codes.update_all(status: Code.statuses['rejected'])

				#create new otp record
				otp = (100000 + rand(100001)).to_s
				code  = @otp_class_record.codes.build(otp: otp, message: "Your 6 digit verification code is #{otp}. Kindly enter the code to verify Contract.", mobile_number: @mobile_number, status: Code.statuses['sent'], expire_at: 300, medium: Code.media['mobile'])
				if code.save
					SmsWorker.perform_async({code_id: code.id})
				end
				return code, 'success'
			else
				return nil, "#{@otp_class_record.class.name} not found."
			end
		else
			return nil, "Mobile number is already used in Dustbin. Please enter another one."
		end
	end

	def verify_otp
		if @code
			wrong_count = @code.unsuccessful_count.to_f
			@message = ""
			verified_date = nil
			if wrong_count >= 3
				status = Code.statuses[:rejected]
			elsif Time.now.utc > (@code.created_at+@code.expire_at.to_f).utc
				status = Code.statuses[:expired]
			elsif @code.otp.to_s == @otp.to_s
				status = Code.statuses[:verified]
				verified_date = Time.now
				verified = (@current_user.verified.to_s.split(",") << "MOBILE").uniq.join(",")
				@current_user.update(contact_num: @code.mobile_number, verified: verified)
				if @params[:contract_status].present?
					@contract.update_columns(status: Contract.statuses[@params[:contract_status]], status_recieved_date: Time.now)
					ActivityService.new('contract.approve_contract', @contract, @current_user.id, {}, @contract.user_id).process

					NotificationWorker.perform_async({note_type_id: @contract.id, current_user: @current_user.id, note_type: 'Contract', action: 'approved'})
					# notify contractor to accept his contract
					MailerWorker.perform_async({type: 'accept_contract', current_user: @current_user.id, contract_id: @contract.id})
				end
			else
				wrong_count += 1
				status = Code.statuses[:wrong_input]
			end
			@code.update(status: status, unsuccessful_count: wrong_count.to_f, verified_date: verified_date)
			if @contract.present?
				ActivityService.new('contract.verify_code', @contract, @current_user.id, {}, @contract.user_id).process
			end
			return @code, "success"
		else
			return @code, "Your OTP record not found. please try generating new OTP."
		end
	end

	def check_mobile_number_uniqueness
		return User.where("contact_num = ? AND id != ?", @mobile_number, @current_user.id).empty?
	end
end
