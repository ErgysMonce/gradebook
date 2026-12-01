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

ActiveRecord::Schema[8.0].define(version: 2026_11_16_100005) do
  create_table "assessment_items", force: :cascade do |t|
    t.integer "course_id", null: false
    t.string "title", null: false
    t.float "weight", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["course_id", "title"], name: "index_assessment_items_on_course_id_and_title", unique: true
    t.index ["course_id"], name: "index_assessment_items_on_course_id"
  end

  create_table "courses", force: :cascade do |t|
    t.integer "instructor_id", null: false
    t.string "code", null: false
    t.string "name", null: false
    t.string "semester", null: false
    t.text "catalog_data"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code", "semester"], name: "index_courses_on_code_and_semester", unique: true
    t.index ["instructor_id"], name: "index_courses_on_instructor_id"
  end

  create_table "enrollments", force: :cascade do |t|
    t.integer "student_id", null: false
    t.integer "course_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["course_id"], name: "index_enrollments_on_course_id"
    t.index ["student_id", "course_id"], name: "index_enrollments_on_student_id_and_course_id", unique: true
    t.index ["student_id"], name: "index_enrollments_on_student_id"
  end

  create_table "grades", force: :cascade do |t|
    t.integer "enrollment_id", null: false
    t.integer "assessment_item_id", null: false
    t.integer "score", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["assessment_item_id"], name: "index_grades_on_assessment_item_id"
    t.index ["enrollment_id", "assessment_item_id"], name: "index_grades_on_enrollment_id_and_assessment_item_id", unique: true
    t.index ["enrollment_id"], name: "index_grades_on_enrollment_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "type", null: false
    t.string "name", null: false
    t.string "surname", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["type"], name: "index_users_on_type"
  end

  add_foreign_key "assessment_items", "courses"
  add_foreign_key "courses", "users", column: "instructor_id"
  add_foreign_key "enrollments", "courses"
  add_foreign_key "enrollments", "users", column: "student_id"
  add_foreign_key "grades", "assessment_items"
  add_foreign_key "grades", "enrollments"
end
