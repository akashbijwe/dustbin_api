# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `rails
# db:schema:load`. When creating a new database, `rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema.define(version: 2021_05_16_072608) do

  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "activities", force: :cascade do |t|
    t.string "trackable_type"
    t.bigint "trackable_id"
    t.string "owner_type"
    t.bigint "owner_id"
    t.string "key"
    t.text "parameters"
    t.string "recipient_type"
    t.bigint "recipient_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["owner_id", "owner_type"], name: "index_activities_on_owner_id_and_owner_type"
    t.index ["owner_type", "owner_id"], name: "index_activities_on_owner_type_and_owner_id"
    t.index ["recipient_id", "recipient_type"], name: "index_activities_on_recipient_id_and_recipient_type"
    t.index ["recipient_type", "recipient_id"], name: "index_activities_on_recipient_type_and_recipient_id"
    t.index ["trackable_id", "trackable_type"], name: "index_activities_on_trackable_id_and_trackable_type"
    t.index ["trackable_type", "trackable_id"], name: "index_activities_on_trackable_type_and_trackable_id"
  end

  create_table "clients", force: :cascade do |t|
    t.string "business_name"
    t.text "address"
    t.string "pin_code"
    t.string "city"
    t.string "state"
    t.string "country"
    t.string "tax_id_type"
    t.string "tax_id_number"
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "deleted", default: false
    t.string "slug"
    t.string "deleted_from"
    t.index ["slug"], name: "index_clients_on_slug", unique: true
    t.index ["user_id"], name: "index_clients_on_user_id"
  end

  create_table "codes", force: :cascade do |t|
    t.string "codable_type"
    t.bigint "codable_id"
    t.integer "status"
    t.string "otp"
    t.text "message"
    t.string "mobile_number"
    t.string "email"
    t.integer "medium"
    t.decimal "expire_at"
    t.text "gateway_response"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "unsuccessful_count", default: "0.0"
    t.datetime "verified_date"
    t.index ["codable_type", "codable_id"], name: "index_codes_on_codable_type_and_codable_id"
  end

  create_table "contacts", force: :cascade do |t|
    t.string "name"
    t.string "email"
    t.string "mobile_number"
    t.string "primary_contact", default: "NO"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "client_id"
    t.index ["client_id"], name: "index_contacts_on_client_id"
  end

  create_table "contracts", force: :cascade do |t|
    t.bigint "client_id"
    t.bigint "user_id"
    t.string "project_name"
    t.date "start_date"
    t.date "end_date"
    t.integer "billing"
    t.date "billing_start_milestone"
    t.date "billing_end_milestone"
    t.string "deposite_required"
    t.integer "deposite_type"
    t.decimal "deposite_amt", precision: 15, scale: 2, default: "0.0"
    t.decimal "deposite_total_amt", precision: 15, scale: 2, default: "0.0"
    t.decimal "total_amount", precision: 15, scale: 2, default: "0.0"
    t.boolean "deleted", default: false
    t.integer "status"
    t.string "slug"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "status_recieved_date"
    t.text "authorized_emails", default: [], array: true
    t.bigint "sender_id"
    t.text "tenant_ids", default: [], array: true
    t.integer "reason"
    t.string "reason_details"
    t.string "deleted_from"
    t.string "remote_ip"
    t.bigint "picture_id"
    t.string "terms_by", default: "dustbin"
    t.bigint "term_id"
    t.integer "current_visited_tab", default: 0
    t.index ["client_id"], name: "index_contracts_on_client_id"
    t.index ["picture_id"], name: "index_contracts_on_picture_id"
    t.index ["term_id"], name: "index_contracts_on_term_id"
    t.index ["user_id"], name: "index_contracts_on_user_id"
  end

  create_table "e_signs", force: :cascade do |t|
    t.bigint "user_id"
    t.bigint "contract_id"
    t.string "created_by_dustbin"
    t.datetime "sign_date"
    t.string "authorized_person_name"
    t.integer "authorized_person_type"
    t.string "resource_class"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "status", default: 0
    t.index ["contract_id"], name: "index_e_signs_on_contract_id"
    t.index ["user_id"], name: "index_e_signs_on_user_id"
  end

  create_table "emails", force: :cascade do |t|
    t.string "emailable_type"
    t.bigint "emailable_id"
    t.string "subject"
    t.text "body"
    t.string "from"
    t.string "to"
    t.string "cc"
    t.string "bcc"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["emailable_type", "emailable_id"], name: "index_emails_on_emailable_type_and_emailable_id"
  end

  create_table "friendly_id_slugs", force: :cascade do |t|
    t.string "slug", null: false
    t.integer "sluggable_id", null: false
    t.string "sluggable_type", limit: 50
    t.string "scope"
    t.datetime "created_at"
    t.index ["slug", "sluggable_type", "scope"], name: "index_friendly_id_slugs_on_slug_and_sluggable_type_and_scope", unique: true
    t.index ["slug", "sluggable_type"], name: "index_friendly_id_slugs_on_slug_and_sluggable_type"
    t.index ["sluggable_type", "sluggable_id"], name: "index_friendly_id_slugs_on_sluggable_type_and_sluggable_id"
  end

  create_table "invoices", force: :cascade do |t|
    t.bigint "user_id"
    t.bigint "client_id"
    t.boolean "deleted", default: false
    t.string "slug"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "total_amount", default: "0.0"
    t.string "deleted_from"
    t.decimal "paid_amt", precision: 15, scale: 2, default: "0.0"
    t.decimal "unpaid_amt", precision: 15, scale: 2, default: "0.0"
    t.integer "discount_type"
    t.decimal "discount_amt", precision: 15, scale: 2, default: "0.0"
    t.text "note"
    t.datetime "issue_date"
    t.integer "status", default: 0
    t.integer "current_visited_tab", default: 0
    t.string "invoice_num"
    t.text "authorized_emails", default: [], array: true
    t.bigint "sender_id"
    t.text "tenant_ids", default: [], array: true
    t.string "name"
    t.decimal "total_discount_amt", precision: 15, scale: 2, default: "0.0"
    t.bigint "picture_id"
    t.decimal "total_tax_amount", precision: 15, scale: 2, default: "0.0"
    t.decimal "amount", precision: 15, scale: 2, default: "0.0"
    t.index ["client_id"], name: "index_invoices_on_client_id"
    t.index ["picture_id"], name: "index_invoices_on_picture_id"
    t.index ["user_id"], name: "index_invoices_on_user_id"
  end

  create_table "item_versions", force: :cascade do |t|
    t.bigint "proposal_version_id"
    t.bigint "item_id"
    t.text "object"
    t.text "object_changes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.decimal "version", default: "0.0"
    t.index ["item_id"], name: "index_item_versions_on_item_id"
    t.index ["proposal_version_id"], name: "index_item_versions_on_proposal_version_id"
    t.index ["user_id"], name: "index_item_versions_on_user_id"
  end

  create_table "items", force: :cascade do |t|
    t.text "name"
    t.text "description"
    t.integer "cost_on"
    t.integer "quantity", default: 0
    t.decimal "cost_per", precision: 15, scale: 2, default: "0.0"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.date "cost_on_start_milestone"
    t.string "itemable_type"
    t.bigint "itemable_id"
    t.date "cost_on_end_milestone"
    t.decimal "total_cost", default: "0.0"
    t.date "billing_start_milestone"
    t.date "billing_end_milestone"
    t.decimal "total_tax_amount", precision: 15, scale: 2, default: "0.0"
    t.decimal "cost", precision: 15, scale: 2, default: "0.0"
    t.index ["itemable_type", "itemable_id"], name: "index_items_on_itemable_type_and_itemable_id"
  end

  create_table "notifications", force: :cascade do |t|
    t.integer "note_type", default: 0
    t.integer "note_type_id"
    t.integer "status", default: 0
    t.integer "actor_id"
    t.string "actor_email"
    t.integer "reciepient_id"
    t.string "reciepient_email"
    t.string "action"
    t.text "note_text"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["actor_email"], name: "index_notifications_on_actor_email"
    t.index ["actor_id"], name: "index_notifications_on_actor_id"
    t.index ["note_type_id"], name: "index_notifications_on_note_type_id"
    t.index ["reciepient_email"], name: "index_notifications_on_reciepient_email"
    t.index ["reciepient_id"], name: "index_notifications_on_reciepient_id"
  end

  create_table "oauth_access_grants", force: :cascade do |t|
    t.bigint "resource_owner_id", null: false
    t.bigint "application_id", null: false
    t.string "token", null: false
    t.integer "expires_in", null: false
    t.text "redirect_uri", null: false
    t.datetime "created_at", null: false
    t.datetime "revoked_at"
    t.string "scopes"
    t.index ["application_id"], name: "index_oauth_access_grants_on_application_id"
    t.index ["resource_owner_id"], name: "index_oauth_access_grants_on_resource_owner_id"
    t.index ["token"], name: "index_oauth_access_grants_on_token", unique: true
  end

  create_table "oauth_access_tokens", force: :cascade do |t|
    t.bigint "resource_owner_id"
    t.bigint "application_id"
    t.string "token", null: false
    t.string "refresh_token"
    t.integer "expires_in"
    t.datetime "revoked_at"
    t.datetime "created_at", null: false
    t.string "scopes"
    t.string "previous_refresh_token", default: "", null: false
    t.index ["application_id"], name: "index_oauth_access_tokens_on_application_id"
    t.index ["refresh_token"], name: "index_oauth_access_tokens_on_refresh_token", unique: true
    t.index ["resource_owner_id"], name: "index_oauth_access_tokens_on_resource_owner_id"
    t.index ["token"], name: "index_oauth_access_tokens_on_token", unique: true
  end

  create_table "oauth_applications", force: :cascade do |t|
    t.string "name", null: false
    t.string "uid", null: false
    t.string "secret", null: false
    t.text "redirect_uri", null: false
    t.string "scopes", default: "", null: false
    t.boolean "confidential", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "owner_id"
    t.string "owner_type"
    t.index ["owner_id", "owner_type"], name: "index_oauth_applications_on_owner_id_and_owner_type"
    t.index ["uid"], name: "index_oauth_applications_on_uid", unique: true
  end

  create_table "orders", force: :cascade do |t|
    t.bigint "user_id"
    t.string "ref_num"
    t.decimal "amount", precision: 15, scale: 2, default: "0.0"
    t.integer "status"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["status"], name: "index_orders_on_status"
    t.index ["user_id"], name: "index_orders_on_user_id"
  end

  create_table "organizations", force: :cascade do |t|
    t.bigint "user_id"
    t.string "name"
    t.text "address"
    t.string "pin_code"
    t.string "city"
    t.string "state"
    t.string "country"
    t.integer "tax_id_type"
    t.string "tax_id_number"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.integer "org_type"
    t.date "date_of_birth"
    t.index ["user_id"], name: "index_organizations_on_user_id"
  end

  create_table "payment_gateways", force: :cascade do |t|
    t.string "name"
    t.string "status"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
  end

  create_table "payments", force: :cascade do |t|
    t.bigint "order_id"
    t.bigint "payment_gateway_id"
    t.decimal "amount", precision: 15, scale: 2
    t.integer "status"
    t.text "gateway_response"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["order_id"], name: "index_payments_on_order_id"
    t.index ["payment_gateway_id"], name: "index_payments_on_payment_gateway_id"
  end

  create_table "picture_versions", force: :cascade do |t|
    t.bigint "proposal_version_id"
    t.bigint "picture_id"
    t.text "object"
    t.text "object_changes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.decimal "version", default: "0.0"
    t.index ["picture_id"], name: "index_picture_versions_on_picture_id"
    t.index ["proposal_version_id"], name: "index_picture_versions_on_proposal_version_id"
    t.index ["user_id"], name: "index_picture_versions_on_user_id"
  end

  create_table "pictures", force: :cascade do |t|
    t.string "name"
    t.string "imageable_type"
    t.bigint "imageable_id"
    t.string "photo"
    t.text "manual_link"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "status", default: 0
    t.index ["imageable_type", "imageable_id"], name: "index_pictures_on_imageable_type_and_imageable_id"
  end

  create_table "plan_subscriptions", force: :cascade do |t|
    t.bigint "user_id"
    t.bigint "plan_id"
    t.bigint "order_id"
    t.decimal "amount", precision: 15, scale: 2, default: "0.0"
    t.datetime "start_date"
    t.datetime "end_date"
    t.integer "status"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["end_date"], name: "index_plan_subscriptions_on_end_date"
    t.index ["order_id"], name: "index_plan_subscriptions_on_order_id"
    t.index ["plan_id"], name: "index_plan_subscriptions_on_plan_id"
    t.index ["start_date"], name: "index_plan_subscriptions_on_start_date"
    t.index ["status"], name: "index_plan_subscriptions_on_status"
    t.index ["user_id"], name: "index_plan_subscriptions_on_user_id"
  end

  create_table "plans", force: :cascade do |t|
    t.string "name"
    t.string "pack_type"
    t.string "price_unit"
    t.integer "price"
    t.string "contract_count"
    t.string "expiry"
    t.string "expiry_unit"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
  end

  create_table "posts", force: :cascade do |t|
    t.bigint "query_id"
    t.bigint "user_id"
    t.text "body"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["query_id"], name: "index_posts_on_query_id"
    t.index ["user_id"], name: "index_posts_on_user_id"
  end

  create_table "proposal_versions", force: :cascade do |t|
    t.bigint "proposal_id"
    t.text "object"
    t.text "object_changes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.decimal "version", default: "0.0"
    t.index ["proposal_id"], name: "index_proposal_versions_on_proposal_id"
    t.index ["user_id"], name: "index_proposal_versions_on_user_id"
  end

  create_table "proposals", force: :cascade do |t|
    t.string "name"
    t.text "description"
    t.date "start_date"
    t.date "end_date"
    t.integer "payment_mode"
    t.integer "payment_term"
    t.string "deposite_required"
    t.decimal "deposite_amt", precision: 15, scale: 2, default: "0.0"
    t.bigint "client_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "status"
    t.decimal "version", precision: 15, scale: 5
    t.boolean "deleted", default: false
    t.date "payment_mode_start_milestone"
    t.bigint "user_id"
    t.date "payment_term_start_milestone"
    t.string "slug"
    t.date "payment_term_end_milestone"
    t.date "payment_mode_end_milestone"
    t.decimal "total_amount", default: "0.0"
    t.text "authorized_emails", default: [], array: true
    t.bigint "sender_id"
    t.text "tenant_ids", default: [], array: true
    t.string "deleted_from"
    t.index ["client_id"], name: "index_proposals_on_client_id"
    t.index ["slug"], name: "index_proposals_on_slug", unique: true
    t.index ["user_id"], name: "index_proposals_on_user_id"
  end

  create_table "queries", force: :cascade do |t|
    t.string "name"
    t.string "email"
    t.text "message"
    t.string "ticket_id"
    t.integer "status", default: 0
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["status"], name: "index_queries_on_status"
    t.index ["ticket_id"], name: "index_queries_on_ticket_id"
  end

  create_table "rules", force: :cascade do |t|
    t.bigint "user_id"
    t.string "key"
    t.text "text"
    t.text "input_values"
    t.text "selected"
    t.string "input_type"
    t.string "for_class"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "sort_order"
    t.index ["key"], name: "index_rules_on_key"
    t.index ["sort_order"], name: "index_rules_on_sort_order"
    t.index ["user_id"], name: "index_rules_on_user_id"
  end

  create_table "session_activities", force: :cascade do |t|
    t.string "activity"
    t.text "remote_ip"
    t.bigint "user_id"
    t.string "login"
    t.datetime "activity_time"
    t.string "platform"
    t.text "signup_source"
    t.string "user_agent"
    t.text "tracking_cookie"
    t.string "email"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.text "location"
    t.text "latitude"
    t.text "longitude"
    t.text "ip_response"
    t.index ["email"], name: "index_session_activities_on_email"
    t.index ["remote_ip"], name: "index_session_activities_on_remote_ip"
    t.index ["user_id"], name: "index_session_activities_on_user_id"
  end

  create_table "settings", force: :cascade do |t|
    t.bigint "contract_id"
    t.string "key"
    t.string "key_types"
    t.string "default_key_type"
    t.text "text"
    t.string "value"
    t.string "input_type"
    t.string "key1"
    t.string "key1_types1"
    t.string "default_key_type1"
    t.text "text1"
    t.string "value1"
    t.string "input_type1"
    t.string "key2"
    t.string "key2_types2"
    t.string "default_key_type2"
    t.text "text2"
    t.string "value2"
    t.string "input_type2"
    t.string "key3"
    t.string "key3_types3"
    t.string "default_key_type3"
    t.text "text3"
    t.string "value3"
    t.string "input_type3"
    t.string "key4"
    t.string "key4_types4"
    t.string "default_key_type4"
    t.text "text4"
    t.string "value4"
    t.string "input_type4"
    t.string "key5"
    t.string "key5_types5"
    t.string "default_key_type5"
    t.text "text5"
    t.string "value5"
    t.string "input_type5"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["contract_id"], name: "index_settings_on_contract_id"
    t.index ["key"], name: "index_settings_on_key"
    t.index ["key1"], name: "index_settings_on_key1"
    t.index ["key2"], name: "index_settings_on_key2"
    t.index ["key3"], name: "index_settings_on_key3"
    t.index ["key4"], name: "index_settings_on_key4"
    t.index ["key5"], name: "index_settings_on_key5"
    t.index ["value"], name: "index_settings_on_value"
    t.index ["value1"], name: "index_settings_on_value1"
    t.index ["value2"], name: "index_settings_on_value2"
    t.index ["value3"], name: "index_settings_on_value3"
    t.index ["value4"], name: "index_settings_on_value4"
    t.index ["value5"], name: "index_settings_on_value5"
  end

  create_table "sub_rules", force: :cascade do |t|
    t.bigint "rule_id"
    t.string "key"
    t.text "key_types"
    t.string "default_key_type"
    t.text "text"
    t.text "input_values"
    t.text "selected"
    t.string "input_type"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_sub_rules_on_key"
    t.index ["rule_id"], name: "index_sub_rules_on_rule_id"
  end

  create_table "taxes", force: :cascade do |t|
    t.integer "name"
    t.integer "tax_type", default: 0
    t.decimal "amount", precision: 15, scale: 2, default: "0.0"
    t.bigint "taxable_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.decimal "tax_amt", precision: 15, scale: 2, default: "0.0"
    t.string "taxable_type"
    t.index ["taxable_id"], name: "index_taxes_on_taxable_id"
  end

  create_table "terms", force: :cascade do |t|
    t.bigint "user_id"
    t.text "data_html"
    t.integer "status", default: 0
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["user_id"], name: "index_terms_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "first_name"
    t.string "last_name"
    t.string "role"
    t.string "contact_num"
    t.string "provider"
    t.string "uid"
    t.string "token"
    t.integer "expires_at"
    t.boolean "expires"
    t.string "refresh_token"
    t.string "slug"
    t.text "verified"
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "confirmation_sent_at"
    t.string "theme_code"
    t.integer "user_type", default: 0
    t.integer "contracts_count"
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["slug"], name: "index_users_on_slug", unique: true
  end

  add_foreign_key "oauth_access_grants", "oauth_applications", column: "application_id"
  add_foreign_key "oauth_access_tokens", "oauth_applications", column: "application_id"
end
