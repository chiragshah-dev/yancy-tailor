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

ActiveRecord::Schema[7.0].define(version: 2024_03_21_124234) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "companies", force: :cascade do |t|
    t.string "name"
    t.string "mobile"
    t.string "email"
    t.string "address"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "customer_particulars", force: :cascade do |t|
    t.bigint "customer_id"
    t.bigint "particular_id"
    t.text "particular_detail"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["customer_id"], name: "index_customer_particulars_on_customer_id"
    t.index ["particular_id"], name: "index_customer_particulars_on_particular_id"
  end

  create_table "customer_payments", force: :cascade do |t|
    t.bigint "sales_invoice_id"
    t.datetime "payment_date"
    t.decimal "payment_amount"
    t.integer "payment_mode"
    t.string "cheque_number"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["sales_invoice_id"], name: "index_customer_payments_on_sales_invoice_id"
  end

  create_table "customers", force: :cascade do |t|
    t.string "name"
    t.string "mobile"
    t.string "address"
    t.string "city"
    t.string "state"
    t.string "country"
    t.string "alternative_mobile"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "employees", force: :cascade do |t|
    t.string "email"
    t.string "name"
    t.string "mobile"
    t.string "address"
    t.string "city"
    t.string "state"
    t.string "country"
    t.datetime "dob"
    t.integer "maritial_status", default: 0
    t.datetime "hiring_date"
    t.string "home_phone"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "particulars", force: :cascade do |t|
    t.string "name"
    t.text "measurement"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "roles", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "sales_invoice_items", force: :cascade do |t|
    t.bigint "particular_id"
    t.bigint "sales_invoice_id"
    t.integer "qty"
    t.decimal "price"
    t.decimal "amount"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["particular_id"], name: "index_sales_invoice_items_on_particular_id"
    t.index ["sales_invoice_id"], name: "index_sales_invoice_items_on_sales_invoice_id"
  end

  create_table "sales_invoices", force: :cascade do |t|
    t.bigint "customer_id"
    t.integer "invoice_number"
    t.datetime "bill_date"
    t.datetime "trial_date"
    t.datetime "delievery_date"
    t.decimal "advance_amount"
    t.decimal "discount_amount"
    t.decimal "total_amount"
    t.decimal "due_amount"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "is_deleted", default: false
    t.index ["customer_id"], name: "index_sales_invoices_on_customer_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email"
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.string "name"
    t.string "phone", null: false
    t.string "address"
    t.string "city"
    t.string "state"
    t.string "country"
    t.datetime "dob"
    t.integer "maritial_status"
    t.datetime "hiring_date"
    t.string "home_phone"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "company_id"
    t.bigint "role_id"
    t.index ["company_id"], name: "index_users_on_company_id"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role_id"], name: "index_users_on_role_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "customer_particulars", "customers"
  add_foreign_key "customer_payments", "sales_invoices"
  add_foreign_key "sales_invoice_items", "particulars"
  add_foreign_key "sales_invoice_items", "sales_invoices"
  add_foreign_key "sales_invoices", "customers"
end
