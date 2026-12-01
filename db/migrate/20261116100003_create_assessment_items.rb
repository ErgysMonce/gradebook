class CreateAssessmentItems < ActiveRecord::Migration[8.0]
  def change
    create_table :assessment_items do |t|
      t.references :course, null: false, foreign_key: true
      t.string :title,  null: false
      t.float  :weight, null: false

      t.timestamps
    end
    add_index :assessment_items, [:course_id, :title], unique: true
  end
end
