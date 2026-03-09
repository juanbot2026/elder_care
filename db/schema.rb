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

ActiveRecord::Schema[8.1].define(version: 2026_03_09_215346) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "appointments", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "date"
    t.string "doctor_name"
    t.bigint "elder_id", null: false
    t.string "location"
    t.text "notes"
    t.boolean "reminder_sent"
    t.datetime "scheduled_at"
    t.string "time"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["elder_id"], name: "index_appointments_on_elder_id"
  end

  create_table "caregivers", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "elder_id", null: false
    t.string "name"
    t.string "phone"
    t.string "relationship"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["elder_id"], name: "index_caregivers_on_elder_id"
    t.index ["user_id"], name: "index_caregivers_on_user_id"
  end

  create_table "contacts", force: :cascade do |t|
    t.text "address"
    t.datetime "created_at", null: false
    t.bigint "elder_id", null: false
    t.string "email"
    t.boolean "is_emergency_contact"
    t.string "name"
    t.text "notes"
    t.string "phone"
    t.string "relationship"
    t.datetime "updated_at", null: false
    t.index ["elder_id"], name: "index_contacts_on_elder_id"
  end

  create_table "elders", force: :cascade do |t|
    t.text "address"
    t.date "birth_date"
    t.datetime "created_at", null: false
    t.string "name"
    t.string "phone"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_elders_on_user_id"
  end

  create_table "medications", force: :cascade do |t|
    t.boolean "active"
    t.datetime "created_at", null: false
    t.string "dosage"
    t.bigint "elder_id", null: false
    t.date "end_date"
    t.string "frequency"
    t.text "instructions"
    t.string "name"
    t.date "start_date"
    t.datetime "updated_at", null: false
    t.index ["elder_id"], name: "index_medications_on_elder_id"
  end

  create_table "reminders", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "medication_id", null: false
    t.text "message"
    t.datetime "scheduled_at"
    t.boolean "sent"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["medication_id"], name: "index_reminders_on_medication_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.integer "role", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "appointments", "elders"
  add_foreign_key "caregivers", "elders"
  add_foreign_key "caregivers", "users"
  add_foreign_key "contacts", "elders"
  add_foreign_key "elders", "users"
  add_foreign_key "medications", "elders"
  add_foreign_key "reminders", "medications"
end
