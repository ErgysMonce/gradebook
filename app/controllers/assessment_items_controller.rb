# assessment items of a course: /courses/:course_id/assessment_items (listed on the course page)
class AssessmentItemsController < ApplicationController
  before_action :enforce_instructor
  before_action :find_course

  def new
    @assessment_item = AssessmentItem.new
  end

  def create
    @assessment_item = @course.assessment_items.build assessment_item_params
    if @assessment_item.save
      flash[:notice] = "Assessment item #{@assessment_item.title} was successfully added!"
      redirect_to course_path(@course)
    else
      render :new, status: 422
    end
  end

  def edit
    @assessment_item = @course.assessment_items.find params[:id]
  end

  def update
    @assessment_item = @course.assessment_items.find params[:id]
    if @assessment_item.update(assessment_item_params)
      flash[:notice] = "Assessment item #{@assessment_item.title} successfully updated!"
      redirect_to course_path(@course)
    else
      render :edit, status: 422
    end
  end

  def destroy
    @assessment_item = @course.assessment_items.find params[:id]
    @assessment_item.destroy
    flash[:notice] = "Assessment item #{@assessment_item.title} and its grades were deleted!"
    redirect_to course_path(@course)
  end

  private

  def find_course
    @course = @current_user.courses.find params[:course_id]
  end

  def assessment_item_params
    params.require(:assessment_item).permit(:title, :weight)
  end
end
