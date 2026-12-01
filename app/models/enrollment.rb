# a student registered in a course (one line of the class roster)
class Enrollment < ApplicationRecord
  belongs_to :student
  belongs_to :course
  has_many :grades, dependent: :destroy

  validates :student_id, uniqueness: { scope: :course_id, message: 'is already registered in this course' }

  # weighted average of the grades entered so far:
  # 0.25*80 + 0.35*70 + 0.40*90 = 80.5 when everything is graded
  def overall_grade
    graded = grades.to_a
    total_weight = graded.sum { |g| g.assessment_item.weight }
    return nil if graded.empty? || total_weight.zero?

    (graded.sum { |g| g.assessment_item.weight * g.score } / total_weight).round(2)
  end
end
