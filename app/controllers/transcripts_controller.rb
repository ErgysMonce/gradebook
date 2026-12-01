# API: GET /students/:id/transcript?start_semester=Fall 2024&end_semester=Spr 2026
# an instructor can read every transcript, a student only his/her own
class TranscriptsController < ApplicationController
  before_action :enforce_login

  def show
    student = Student.find params[:id]
    if @current_user.student? && @current_user != student
      return deny_access('You can only see your own transcript.')
    end

    from = params[:start_semester]
    to = params[:end_semester]
    if [from, to].any? { |s| s.present? && s !~ Semester::FORMAT }
      return render :json => { error: 'Semesters must look like Fall 2025, Spr 2026 or Sum 2026' }, status: 422
    end

    render :json => { student: student, semesters: student.transcript(from, to) }
  end
end
