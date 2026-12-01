# the logged in student's courses and grades (read only)
class MyCoursesController < ApplicationController
  before_action :enforce_student

  # student's main page
  def index
    @enrollments = @current_user.enrollments.includes(:course, grades: :assessment_item).sort_by { |e| e.course.sort_key }
  end

  def show
    @enrollment = @current_user.enrollments.find_by!(course_id: params[:id])
    @course = @enrollment.course
    @grades = @enrollment.grades.includes(:assessment_item).index_by(&:assessment_item_id)
  end
end
