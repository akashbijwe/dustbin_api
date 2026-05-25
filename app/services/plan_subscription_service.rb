class PlanSubscriptionService

	def initialize(data)
		@type = data['type']
		@current_user = User.find_by_id(data['current_user_id'])
	end

	# Offline Payment
	def activate_beginner_plan
		beginner_plan = Plan.beginner.last
		if beginner_plan.present?
			# while subscribing beginner plan we will consider payment gateway as DustbinWorkOfflinePayment
			# create order with success status
			order_id = "00"+@current_user.id.to_s+Time.now.strftime("%d%M%S").to_s
			order = @current_user.orders.build({amount: beginner_plan.price, status: Order.statuses['success'], ref_num: order_id})

			# create payment record with success status
			payment_gateway = PaymentGateway.find_by(name: 'DustbinWorkOfflinePayment')
			order.build_payment({payment_gateway_id: payment_gateway.id, amount: order.amount, status: Payment.statuses['success'], gateway_response: 'No Payment for beginner plan'})

			# create PlanSubscription with active status
			if beginner_plan.days?
				expiry_date = Time.now + beginner_plan.expiry.to_i.days
			elsif beginner_plan.month?
				expiry_date = Time.now + beginner_plan.expiry.to_i.days
			elsif beginner_plan.year?
				expiry_date = Time.now + beginner_plan.expiry.to_i.days
			end
			order.build_plan_subscription({user_id: @current_user.id, plan_id: beginner_plan.id, amount: order.amount, start_date: Time.now, end_date: expiry_date, status: PlanSubscription.statuses['active']})
			order.save

			# E-mail to notify user about plan subscriptions
			#UserMailer.notify_plan_subscription(order).deliver!
		end
	end

	# Online payment
	def activate_plan
	end
end