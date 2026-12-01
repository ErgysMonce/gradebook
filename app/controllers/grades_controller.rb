# grades of one student in one course: /courses/:course_id/enrollments/:enrollment_id/grades
class GradesController < ApplicationController
  before_action :enforce_instructor
  before_action :find_enrollment

  def index
    @grades = @enrollment.grades.includes(:assessment_item).index_by(&:assessment_item_id)
  end

  def new
    @grade = Grade.new(assessment_item_id: params[:assessment_item_id])
    @items = ungraded_items
  end

  def create
    @grade = @enrollment.grades.build params.require(:grade).permit(:assessment_item_id, :score)
    if @grade.save
      flash[:notice] = "#{@grade.description}."
      redirect_to course_enrollment_grades_path(@course, @enrollment)
    else
      @items = ungraded_items
      render :new, status: 422
    end
  end

  def edit
    @grade = @enrollment.grades.find params[:id]
  end

  def update
    @grade = @enrollment.grades.find params[:id]
    # only the score can change, not the assessment item
    if @grade.update(params.require(:grade).permit(:score))
      flash[:notice] = "Grade updated: #{@grade.description}."
      redirect_to course_enrollment_grades_path(@course, @enrollment)
    else
      render :edit, status: 422
    end
  end

  def destroy
    @grade = @enrollment.grades.find params[:id]
    @grade.destroy
    flash[:notice] = "The #{@grade.assessment_item.title} grade was deleted!"
    redirect_to course_enrollment_grades_path(@course, @enrollment)
  end

  private

  def find_enrollment
    @course = @current_user.courses.find params[:course_id]
    @enrollment = @course.enrollments.find params[:enrollment_id]
  end

  def ungraded_items
    @course.assessment_items.where.not(id: @enrollment.grades.pluck(:assessment_item_id))
  end
end
