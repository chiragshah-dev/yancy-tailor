class UsersController < ApplicationController
  def change_password
    if current_user.update_with_password(user_password_params)
      sign_out(current_user)
      redirect_to new_user_session_path, notice: "Password updated successfully! Please login to continue."
    else
      render json: { status: 0, errors: current_user.errors.full_messages }
    end
  end

  private

  def user_password_params 
    params.require(:user).permit(:current_password, :password, :password_confirmation)
  end
end
