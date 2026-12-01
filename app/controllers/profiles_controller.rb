# personal info of the logged in instructor
class ProfilesController < ApplicationController
  before_action :enforce_instructor

  def show
  end

  def edit
    @user = @current_user
  end

  def update
    # a separate copy, so a failed update does not change the name in the header
    @user = User.find @current_user.id
    if @user.update(profile_params)
      flash[:notice] = 'Personal info successfully updated!'
      redirect_to profile_path
    else
      render :edit, status: 422
    end
  end

  private

  def profile_params
    ignore_blank_password params.require(:user).permit(:name, :surname, :email, :password, :password_confirmation)
  end
end
