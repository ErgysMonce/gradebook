# API: POST /grade_submissions (instructor only)
# { "grades": [ { "student_id": 3, "course_code": "CS101", "semester": "Fall 2025",
#                 "assessment_title": "Final Exam", "grade": 85 } ] }
# Existing grades are updated, new ones created. Each entry is saved on its own;
# the response lists the entries that could not be saved.
class GradeSubmissionsController < ApplicationController
  before_action :enforce_instructor

  def create
    entries = params.permit(grades: [:student_id, :course_code, :semester, :assessment_title, :grade]).fetch(:grades, [])
    if entries.empty?
      return render :json => { error: 'No grades given' }, status: 422
    end

    saved = 0
    errors = []
    entries.each_with_index do |entry, index|
      grade = Grade.for_entry(@current_user, entry)
      if grade.nil?
        errors << { entry: index, message: 'Course, registered student or assessment item not found' }
      elsif grade.save
        saved += 1
      else
        errors << { entry: index, message: grade.errors.full_messages.join(', ') }
      end
    end

    render :json => { saved: saved, errors: errors }, status: (errors.empty? ? 201 : 422)
  end
end
