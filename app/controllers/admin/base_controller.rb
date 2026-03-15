module Admin
  class BaseController < ActionController::Base
    layout "admin"

    helper_method :current_admin_user

    before_action :require_admin_authentication

    private

    def current_admin_user
      @current_admin_user ||= User.find_by(id: session[:admin_user_id])
    end

    def require_admin_authentication
      return if current_admin_user&.admin_panel_access?

      session.delete(:admin_user_id)
      redirect_to admin_login_path, alert: "Please sign in to continue."
    end

    def require_full_admin!
      return if current_admin_user&.full_admin_access?

      redirect_to admin_root_path, alert: "Only admins can access that section."
    end

    def require_event_admin!
      return if current_admin_user&.admin_panel_access?

      redirect_to admin_login_path, alert: "Please sign in to continue."
    end
  end
end
