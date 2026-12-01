# public pages, no login needed
class WelcomeController < ApplicationController
  def index
    @semesters = Course.recent_semesters
    @courses = Course.where(semester: @semesters).includes(:instructor, :enrollments).sort_by(&:sort_key)
  end

  # shown in a popup when called with AJAX (see statistics_popup.js)
  def statistics
    @course = Course.find params[:id]
    @statistics = @course.statistics
    render(:partial => 'statistics') if request.xhr?
  end
end
