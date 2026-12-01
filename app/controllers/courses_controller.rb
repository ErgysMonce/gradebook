# the logged in instructor's courses (another instructor's course gives "not found")
class CoursesController < ApplicationController
  before_action :enforce_instructor

  def index
    @courses = @current_user.courses.includes(:enrollments, :assessment_items).sort_by(&:sort_key)
  end

  def show
    @course = @current_user.courses.find params[:id]
  end

  def new
    @course = Course.new
  end

  def create
    @course = @current_user.courses.build course_params
    if @course.save
      flash[:notice] = "Course #{@course.label} was successfully created!"
      redirect_to course_path(@course)
    else
      render :new, status: 422
    end
  end

  def edit
    @course = @current_user.courses.find params[:id]
  end

  def update
    @course = @current_user.courses.find params[:id]
    if @course.update(course_params)
      flash[:notice] = "Course #{@course.label} successfully updated!"
      redirect_to course_path(@course)
    else
      render :edit, status: 422
    end
  end

  def destroy
    @course = @current_user.courses.find params[:id]
    @course.destroy
    flash[:notice] = "Course #{@course.label} successfully deleted!"
    redirect_to courses_path
  end

  private

  def course_params
    params.require(:course).permit(:code, :name, :semester, :catalog_data)
  end
end
