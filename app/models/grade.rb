class Grade < ApplicationRecord
  belongs_to :enrollment
  belongs_to :assessment_item

  validates :score, presence: true,
                    numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 120 }
  validates :assessment_item_id, uniqueness: { scope: :enrollment_id, message: 'already has a grade for this student' }
  validate :item_of_the_same_course

  # e.g. 'Ana Hoxha scored 85 in Final Exam of course CS101, Fall 2025'
  def description
    "#{enrollment.student.full_name} scored #{score} in #{assessment_item.title} of course #{enrollment.course.label}"
  end

  # Finds (or builds) the grade described by one entry of the Submit Grade API and sets its score.
  # Returns nil if the course, the registered student or the assessment item does not exist.
  def self.for_entry(instructor, entry)
    course = instructor.courses.find_by(code: entry[:course_code].to_s.upcase, semester: entry[:semester])
    return nil unless course

    enrollment = course.enrollments.find_by(student_id: entry[:student_id])
    item = course.assessment_items.find_by(title: entry[:assessment_title])
    return nil unless enrollment && item

    grade = enrollment.grades.find_or_initialize_by(assessment_item_id: item.id)
    grade.score = entry[:grade]
    grade
  end

  private

  def item_of_the_same_course
    if enrollment && assessment_item && enrollment.course_id != assessment_item.course_id
      errors.add(:assessment_item, 'does not belong to this course')
    end
  end
end
