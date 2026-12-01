class Course < ApplicationRecord
  belongs_to :instructor
  has_many :assessment_items, -> { order(:id) }, dependent: :destroy
  has_many :enrollments, dependent: :destroy
  has_many :students, through: :enrollments

  before_validation :upcase_code

  # the same code may be offered again in another semester (e.g. CS101 Fall 2024 and Fall 2025)
  validates :code, presence: true, length: { in: 5..6 },
                   uniqueness: { scope: :semester, message: 'is already used in this semester' }
  validates :name, presence: true, length: { maximum: 50 }
  validates :semester, presence: true, length: { maximum: 10 },
                       format: { with: Semester::FORMAT, message: 'must look like Fall 2025, Spr 2026 or Sum 2026' }
  validates :catalog_data, length: { maximum: 500 }

  # semesters shown on the welcome page
  def self.recent_semesters
    Semester.recent(Course.distinct.pluck(:semester))
  end

  # e.g. 'CS101, Fall 2025'
  def label
    "#{code}, #{semester}"
  end

  # newest semester first, then by code
  def sort_key
    [-Semester.key(semester), code]
  end

  def total_weight
    assessment_items.sum(&:weight)
  end

  def weights_complete?
    (total_weight - 1).abs < 0.0001
  end

  # count, min, max, mean and standard deviation of the students' overall grades
  def statistics
    grades = enrollments.includes(grades: :assessment_item).map(&:overall_grade).compact
    return { count: 0 } if grades.empty?

    mean = grades.sum / grades.size
    deviation = Math.sqrt(grades.sum { |g| (g - mean)**2 } / grades.size)
    { count: grades.size, min: grades.min, max: grades.max, mean: mean.round(2), deviation: deviation.round(2) }
  end

  private

  def upcase_code
    self.code = code.strip.upcase if code
  end
end
