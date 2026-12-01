class SessionsController < ApplicationController
  def new
    redirect_to home_path if logged_in?
  end

  def create
    user = User.authenticate(params[:user] || {})
    if user
      session[:user_id] = user.id
      flash[:notice] = "#{user.full_name} successfully logged in!"
      redirect_to(user.instructor? ? instructor_home_path : student_home_path)
    else
      @user = User.new(email: params.dig(:user, :email))
      flash.now[:warning] = 'Could not log in: wrong email or password.'
      render :new, status: 422
    end
  end

  def destroy
    session.delete :user_id
    flash[:notice] = 'You have been logged out.'
    redirect_to welcome_path
  end
end
