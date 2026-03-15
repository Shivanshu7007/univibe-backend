module Admin
  class SessionsController < ActionController::Base
    layout "admin_auth"

    def new; end

    def create
      user = User.find_by(email: params[:email].to_s.strip.downcase)

      if user&.authenticate(params[:password].to_s) && user.admin_panel_access?
        session[:admin_user_id] = user.id
        redirect_to admin_root_path, notice: "Welcome back, #{user.full_name.presence || user.email}."
      else
        flash.now[:alert] = "Invalid admin credentials."
        render :new, status: :unprocessable_entity
      end
    end

    def destroy
      session.delete(:admin_user_id)
      redirect_to admin_login_path, notice: "Signed out successfully."
    end
  end
end
