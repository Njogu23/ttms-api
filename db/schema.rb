# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_03_20_210003) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "agencies", force: :cascade do |t|
    t.jsonb "branding", default: {}
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.jsonb "settings", default: {}
    t.string "status", default: "trial", null: false
    t.string "stripe_customer_id"
    t.string "stripe_subscription_id"
    t.string "subdomain", null: false
    t.date "trial_ends_at"
    t.datetime "updated_at", null: false
    t.index ["status"], name: "index_agencies_on_status"
    t.index ["stripe_customer_id"], name: "index_agencies_on_stripe_customer_id", unique: true
    t.index ["subdomain"], name: "index_agencies_on_subdomain", unique: true
  end

  create_table "jwt_denylist", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "exp", null: false
    t.string "jti", null: false
    t.datetime "updated_at", null: false
    t.index ["jti"], name: "index_jwt_denylist_on_jti"
  end

  create_table "quotation_days", force: :cascade do |t|
    t.bigint "agency_id", null: false
    t.datetime "created_at", null: false
    t.date "date"
    t.integer "day_number", null: false
    t.text "description"
    t.integer "position"
    t.bigint "quotation_id", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["agency_id"], name: "index_quotation_days_on_agency_id"
    t.index ["position"], name: "index_quotation_days_on_position"
    t.index ["quotation_id", "day_number"], name: "index_quotation_days_on_quotation_id_and_day_number", unique: true
    t.index ["quotation_id"], name: "index_quotation_days_on_quotation_id"
  end

  create_table "quotation_items", force: :cascade do |t|
    t.bigint "agency_id", null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name", null: false
    t.text "notes"
    t.integer "position"
    t.integer "quantity", default: 1, null: false
    t.bigint "quotation_day_id", null: false
    t.bigint "rate_id"
    t.bigint "service_id"
    t.integer "total_cost_cents", default: 0, null: false
    t.integer "total_price_cents", default: 0, null: false
    t.integer "unit_cost_cents", default: 0, null: false
    t.integer "unit_price_cents", default: 0, null: false
    t.string "unit_type"
    t.datetime "updated_at", null: false
    t.index ["agency_id"], name: "index_quotation_items_on_agency_id"
    t.index ["position"], name: "index_quotation_items_on_position"
    t.index ["quotation_day_id"], name: "index_quotation_items_on_quotation_day_id"
    t.index ["rate_id"], name: "index_quotation_items_on_rate_id"
    t.index ["service_id"], name: "index_quotation_items_on_service_id"
  end

  create_table "quotations", force: :cascade do |t|
    t.bigint "agency_id", null: false
    t.string "client_email"
    t.string "client_name", null: false
    t.string "client_phone"
    t.datetime "created_at", null: false
    t.string "currency", default: "USD", null: false
    t.decimal "default_markup_percentage", precision: 10, scale: 4, default: "0.0"
    t.integer "group_size"
    t.string "markup_type", default: "percentage", null: false
    t.text "notes"
    t.integer "number_of_rooms"
    t.integer "profit_cents", default: 0
    t.string "quotation_number"
    t.string "status", default: "draft", null: false
    t.string "title", null: false
    t.integer "total_cost_cents", default: 0
    t.integer "total_price_cents", default: 0
    t.date "travel_end_date"
    t.date "travel_start_date"
    t.datetime "updated_at", null: false
    t.date "valid_until"
    t.index ["agency_id", "quotation_number"], name: "index_quotations_on_agency_id_and_quotation_number", unique: true
    t.index ["agency_id"], name: "index_quotations_on_agency_id"
    t.index ["status"], name: "index_quotations_on_status"
    t.index ["travel_start_date"], name: "index_quotations_on_travel_start_date"
  end

  create_table "rates", force: :cascade do |t|
    t.bigint "agency_id", null: false
    t.integer "amount_cents", null: false
    t.datetime "created_at", null: false
    t.string "currency", default: "USD", null: false
    t.integer "pax_tier_max"
    t.integer "pax_tier_min"
    t.boolean "resident", default: false, null: false
    t.string "season_name"
    t.bigint "service_id", null: false
    t.datetime "updated_at", null: false
    t.date "valid_from"
    t.date "valid_to"
    t.index ["agency_id"], name: "index_rates_on_agency_id"
    t.index ["resident"], name: "index_rates_on_resident"
    t.index ["season_name"], name: "index_rates_on_season_name"
    t.index ["service_id"], name: "index_rates_on_service_id"
    t.index ["valid_from", "valid_to"], name: "index_rates_on_valid_from_and_valid_to"
  end

  create_table "services", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.bigint "agency_id", null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name", null: false
    t.string "service_type"
    t.bigint "supplier_id", null: false
    t.string "unit_type", null: false
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_services_on_active"
    t.index ["agency_id"], name: "index_services_on_agency_id"
    t.index ["supplier_id"], name: "index_services_on_supplier_id"
    t.index ["unit_type"], name: "index_services_on_unit_type"
  end

  create_table "suppliers", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.bigint "agency_id", null: false
    t.string "contact_email"
    t.string "contact_phone"
    t.datetime "created_at", null: false
    t.string "location"
    t.string "name", null: false
    t.text "notes"
    t.string "supplier_type", null: false
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_suppliers_on_active"
    t.index ["agency_id"], name: "index_suppliers_on_agency_id"
    t.index ["supplier_type"], name: "index_suppliers_on_supplier_type"
  end

  create_table "users", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.bigint "agency_id", null: false
    t.datetime "created_at", null: false
    t.datetime "current_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "first_name", null: false
    t.datetime "last_active_at"
    t.string "last_name", null: false
    t.datetime "last_sign_in_at"
    t.string "last_sign_in_ip"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.string "role", default: "agent", null: false
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["agency_id", "email"], name: "index_users_on_agency_id_and_email", unique: true
    t.index ["agency_id"], name: "index_users_on_agency_id"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
  end

  add_foreign_key "quotation_days", "agencies"
  add_foreign_key "quotation_days", "quotations"
  add_foreign_key "quotation_items", "agencies"
  add_foreign_key "quotation_items", "quotation_days"
  add_foreign_key "quotation_items", "rates"
  add_foreign_key "quotation_items", "services"
  add_foreign_key "quotations", "agencies"
  add_foreign_key "rates", "agencies"
  add_foreign_key "rates", "services"
  add_foreign_key "services", "agencies"
  add_foreign_key "services", "suppliers"
  add_foreign_key "suppliers", "agencies"
  add_foreign_key "users", "agencies"
end
