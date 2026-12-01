class AssessmentItem < ApplicationRecord
  belongs_to :course
  has_many :grades, dependent: :destroy

  validates :title, presence: true, length: { maximum: 30 },
                    uniqueness: { scope: :course_id, message: 'is already used in this course' }
  validates :weight, presence: true,
                     numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }
end
