class Admin::PortalsController < Admin::AdminController

	def index
		@contracts_count = Contract.count
		@client_count = Client.count
		@invoice_count = Invoice.count
	end
end
