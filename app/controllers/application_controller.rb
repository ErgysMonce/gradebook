class ApplicationController < ActionController::Base
  # API clients send email + password with HTTP Basic and have no CSRF token
  skip_forgery_protection if: :api_request?

  before_action :set_current_user
  helper_method :logged_in?

  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found

  protected

  def logged_in?
    @current_user.present?
  end

  # browser: user id saved in the session at login; API: HTTP Basic email + password
  def set_current_user
    if session[:user_id]
      @current_user = User.find_by(id: session[:user_id])
    elsif api_request?
      @current_user = authenticate_with_http_basic do |email, password|
        User.authenticate(email: email, password: password)
      end
    end
  end

  def api_request?
    request.format.json? && request.authorization.present?
  end

  def enforce_login
    return if logged_in?

    if request.format.json?
      render :json => { error: 'Authentication required' }, status: 401
    else
      flash[:warning] = 'Please log in first.'
      redirect_to login_path
    end
  end

  def enforce_instructor
    if !logged_in?
      enforce_login
    elsif !@current_user.instructor?
      deny_access
    end
  end

  def enforce_student
    if !logged_in?
      enforce_login
    elsif !@current_user.student?
      deny_access
    end
  end

  def deny_access(message = 'You are not allowed to see that page.')
    if request.format.json?
      render :json => { error: message }, status: 403
    else
      flash[:warning] = message
      redirect_to home_path
    end
  end

  # main page of the logged in user
  def home_path
    @current_user.instructor? ? instructor_home_path : student_home_path
  end

  # an empty password field on an edit form means "keep the current password"
  def ignore_blank_password(permitted)
    if permitted[:password].blank?
      permitted.delete(:password)
      permitted.delete(:password_confirmation)
    end
    permitted
  end

  def record_not_found
    if request.format.json?
      render :json => { error: 'Record not found' }, status: 404
    else
      flash[:warning] = 'Sorry, we could not find what you were looking for.'
      redirect_to(logged_in? ? home_path : welcome_path)
    end
  end
end
