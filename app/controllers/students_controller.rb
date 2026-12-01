# Students: HTML pages for the instructor and the JSON API (ICRUD) in one controller.
class StudentsController < ApplicationController
  before_action :enforce_instructor

  def index
    @students = Student.order(:surname, :name)
    respond_to do |format|
      format.html
      format.json { render :json => @students }
    end
  end

  def show
    @student = Student.find params[:id]
    @enrollments = @student.enrollments.includes(:course, grades: :assessment_item).sort_by { |e| e.course.sort_key }
    respond_to do |format|
      format.html
      format.json { render :json => @student }
    end
  end

  def new
    @student = Student.new
  end

  def create
    @student = Student.new student_params
    respond_to do |format|
      if @student.save
        format.html do
          flash[:notice] = "Student #{@student.full_name} was successfully created!"
          redirect_to students_path
        end
        format.json { render :json => @student, status: 201 }
      else
        format.html { render :new, status: 422 }
        format.json { render :json => { errors: @student.errors.full_messages }, status: 422 }
      end
    end
  end

  def edit
    @student = Student.find params[:id]
  end

  def update
    @student = Student.find params[:id]
    respond_to do |format|
      if @student.update(student_params)
        format.html do
          flash[:notice] = "Student #{@student.full_name} successfully updated!"
          redirect_to student_path(@student)
        end
        format.json { render :json => @student }
      else
        format.html { render :edit, status: 422 }
        format.json { render :json => { errors: @student.errors.full_messages }, status: 422 }
      end
    end
  end

  def destroy
    @student = Student.find params[:id]
    @student.destroy
    respond_to do |format|
      format.html do
        flash[:notice] = "Student #{@student.full_name} successfully deleted!"
        redirect_to students_path
      end
      format.json { head 204 }
    end
  end

  private

  def student_params
    ignore_blank_password params.require(:student).permit(:name, :surname, :email, :password, :password_confirmation)
  end
end
