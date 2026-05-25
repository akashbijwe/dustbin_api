{
	"rule" => {
		key: 'OWNER_RIGHTS',
		text: 'Ownership rights',
		input_values: ['My work will be "made of hire" owned by my client','I will retain ownership and license my work to client'],
		selected: 'My work will be "made of hire" owned by my client',
		input_type: 'Dropdown',
		sort_order: 1,
		sub_rule: []
	},
	"rule" =>{
		key: 'RETAIN_RIGHT',
		text: "Retain right to include work attribution in your portfolio ?",
		input_values: ["YES", "NO"],
		selected: "YES",
		input_type: "Radio",
		sort_order: 2,
		sub_rule: []
	},
	"rule" =>{
		key: 'PAYMENT_TERM',
		text: "Payment terms",
		input_values: ["7 Days", "15 Days", "30 Days"],
		selected: "30 Days",
		input_type: "Dropdown",
		sort_order: 3,
		sub_rule: []
	},
	"rule" =>{
		key: 'LATE_PAYMENT_FEE',
		text: "Late payment fee",
		input_values: ["YES", "NO"],
		selected: "YES",
		input_type: "Radio",
		sort_order: 4,
		sub_rule: => [
			"0" => {
				key: 'LATE_FEES',
				key_types: ["Percentage", "Rupee"],
				default_key_type: 'Rupee',
				text: "Late fees",
				input_values: '',
				selected: ''
				input_type: 'Text'
			}
		]
	},
	"rule" =>{
		key: 'PROJECT_TERMINATION',
		text: "Project termination notice period",
		input_values: ["1 Week", "2 Week", "3 Week"],
		selected: "1 Week",
		input_type: "Radio",
		sort_order: 5,
		sub_rule: []
	},
	"rule" =>{
		key: 'CANCELLATION_FEE',
		text: "Add cancellation fee amount?",
		input_values: ["YES", "NO"],
		selected: "NO",
		input_type: "Radio",
		sort_order: 6,
		#New added
		sub_rule: => [
			"0" => {
				key: 'CANCELLATION_AMOUNT',
				key_types: ["Percentage", "Rupee"],
				default_key_type: 'Rupee',
				text: "Cancellation Amount",
				input_values: '',
				selected: ''
				input_type: 'Text'
			}
		]
	},
	"rule" =>{
		key: 'REVISION_REQUEST',
		text: "Limit number of revision request?",
		input_values: ["YES", "NO"],
		selected: "NO",
		input_type: "Radio",
		sort_order: 7,
		sub_rule: []
	},
	"rule" =>{
		key: 'ADD_NON_COMPETE',
		text: "Add Non-compete",
		input_values: ["YES", "NO"],
		selected: "NO",
		input_type: "Radio",
		sort_order: 8,
		sub_rule: []
	},
	"rule" =>{
		key: 'EXPIRATION_DATE',
		text: "Expiration date",
		input_values: [],
		selected: '',
		input_type: "Date",
		sort_order: 9,
		sub_rule: []
	},
	"rule" =>{
		key: 'HARASSAMENT',
		text: "Add sexual harassament clause?",
		input_values: ["YES", "NO"],
		selected: 'YES',
		input_type: "Radio",
		sort_order: 10,
		sub_rule: []
	},
	"rule" =>{
		key: 'ANNOTATIONS',
		text: "Annotations & Alterations",
		input_values: ["YES", "NO"],
		selected: "NO",
		input_type: "Radio",
		#New added
		sort_order: 11,
		sub_rule: => [
			"0" => {
				key: 'ANNOTATIONS_NOTE',
				key_types: [],
				default_key_type: '',
				text: "Note|If you need to make changes, make sure that it doesn’t conflict with other statements in the contract. We recommend to seek professional legal help",
				input_values: '',
				selected: ''
				input_type: 'Text'
			}
		]
	},
	"rule" =>{
		key: 'REVISION_NUMBER',
		text: "Feedback",
		input_values: ["YES", "NO"],
		selected: "NO",
		input_type: "Radio",
		#New added
		sort_order: 12,
		sub_rule: => [
			"0" => {
				key: 'NUMBER_DETAILS',
				key_types: [],
				default_key_type: '',
				text: "Number",
				input_values: '',
				selected: ''
				input_type: 'Text'
			}
		]
	},
}
