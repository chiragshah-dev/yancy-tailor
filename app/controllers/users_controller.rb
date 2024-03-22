class UsersController < ApplicationController
  def change_password
    if current_user.update_with_password(user_password_params)
      sign_out(current_user)
      redirect_to new_user_session_path, notice: "Password updated successfully! Please login to continue."
    else
      render json: { status: 0, errors: current_user.errors.full_messages }
    end
  end

  def profile; end

  def update_profile
    if current_user.update(user_params)
      redirect_back(fallback_location: update_profile_path, flash: { notice: "User details updated successfully." } )
    else
      render :profile, status: 422
    end
  end

  def update_profile_image
    if current_user.update(profile_image: params[:profile_image])
      render json: { message: "Profile image updated successfully.", newImageUrl: url_for(current_user.profile_image) }
    else
      render json: { message: "Profile image is not updated." }
    end
  end

  def remove_profile_image
    if current_user.persisted? && current_user.profile_image.attached?
      current_user.profile_image.purge
      render json: { message: "Profile image removed successfully.", newImageUrl: ActionController::Base.helpers.asset_url('profile.png') }
    else
      render json: { message: "Profile image not attached." }
    end
  end

  private

  def user_password_params 
    params.require(:user).permit(:current_password, :password, :password_confirmation)
  end

  def user_params 
    params.require(:user).permit(:name, :address, :city, :state, :country, :dob, :maritial_status, :home_phone)
  end
end
