# class roster of a course: list, add and remove students (no update)
class EnrollmentsController < ApplicationController
  before_action :enforce_instructor
  before_action :find_course

  def index
    @enrollment = Enrollment.new
    load_roster
  end

  def create
    @enrollment = Enrollment.new(course: @course, student_id: params.dig(:enrollment, :student_id))
    if @enrollment.save
      flash[:notice] = "#{@enrollment.student.full_name} was added to #{@course.label}!"
      redirect_to course_enrollments_path(@course)
    else
      load_roster
      render :index, status: 422
    end
  end

  def destroy
    enrollment = @course.enrollments.find params[:id]
    enrollment.destroy
    flash[:notice] = "#{enrollment.student.full_name} was removed from #{@course.label}!"
    redirect_to course_enrollments_path(@course)
  end

  private

  def find_course
    @course = @current_user.courses.find params[:course_id]
  end

  def load_roster
    @enrollments = @course.enrollments.includes(:student, grades: :assessment_item)
                          .sort_by { |e| [e.student.surname, e.student.name] }
    @available_students = Student.order(:surname, :name).where.not(id: @course.enrollments.select(:student_id))
  end
end
