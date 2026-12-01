class InstructorsController < ApplicationController
  before_action :enforce_instructor

  # instructor's main page
  def home
    @courses_count = @current_user.courses.count
    @students_count = Student.count
  end
end
