module Admin
  class AdminUsersController < BaseController
    before_action :require_full_admin!
    before_action :set_admin_user, only: %i[show edit update destroy]

    def index
      @users = admin_user_scope.order(created_at: :desc)
    end

    def new
      @user = User.new(role: "event_manager")
    end

    def create
      @user = User.new(normalized_user_params)
      @user.university ||= default_admin_university
      @user.verification_status ||= "verified"
      @user.verified_at ||= Time.current
      @user.onboarding_completed = false if @user.onboarding_completed.nil?

      if @user.save
        redirect_to admin_admin_user_path(@user), notice: "Admin user created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def show; end

    def edit; end

    def update
      @user.university ||= default_admin_university

      if @user.update(normalized_user_params)
        redirect_to admin_admin_user_path(@user), notice: "Admin user updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @user.destroy!
      redirect_to admin_admin_users_path, notice: "Admin user deleted."
    end

    private

    def set_admin_user
      @user = admin_user_scope.find(params[:id])
    end

    def admin_user_scope
      User.includes(:university, :campus_posts, :created_events, :sent_messages).where(role: %w[admin event_manager])
    end

    def user_params
      params.require(:user).permit(
        :email,
        :role,
        :password,
        :password_confirmation
      )
    end

    def normalized_user_params
      attrs = user_params.to_h
      attrs["role"] = attrs["role"] == "sub_admin" ? "event_manager" : attrs["role"]
      attrs.delete("password") if attrs["password"].blank?
      attrs.delete("password_confirmation") if attrs["password_confirmation"].blank?
      attrs
    end

    def default_admin_university
      University.order(:created_at).first || University.create!(
        name: "UniVibe Operations Campus",
        slug: "univibe-operations-campus",
        country_code: "IN",
        active: true,
        onboarding_enabled: false
      )
    end
  end
end
