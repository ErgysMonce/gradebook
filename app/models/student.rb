class Student < User
  has_many :enrollments, dependent: :destroy
  has_many :courses, through: :enrollments

  # shown in the "add student to course" drop-down
  def label
    "#{surname} #{name} (#{email})"
  end

  # courses with the overall grade, grouped per semester (oldest first),
  # optionally only between two semesters
  def transcript(from = nil, to = nil)
    list = enrollments.includes(:course, grades: :assessment_item).to_a
    list = list.select { |e| Semester.key(e.course.semester) >= Semester.key(from) } if from.present?
    list = list.select { |e| Semester.key(e.course.semester) <= Semester.key(to) } if to.present?

    list.group_by { |e| e.course.semester }.sort_by { |semester, _| Semester.key(semester) }.map do |semester, semester_list|
      courses = semester_list.map do |e|
        { code: e.course.code, name: e.course.name, overall_grade: e.overall_grade }
      end
      { semester: semester, courses: courses }
    end
  end
end
