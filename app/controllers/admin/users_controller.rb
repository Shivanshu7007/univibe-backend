module Admin
  class UsersController < BaseController
    before_action :require_full_admin!

    def index
      @users = student_scope.includes(:university).order(created_at: :desc)
    end

    def show
      @user = user_scope.find(params[:id])
    end

    def edit
      @user = user_scope.find(params[:id])
      @universities = University.order(:name)
    end

    def update
      @user = user_scope.find(params[:id])
      @universities = University.order(:name)

      if @user.update(normalized_user_params)
        redirect_to admin_user_path(@user), notice: "User updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def verify
      @user = user_scope.find(params[:id])
      @user.update!(verification_status: "verified", verified_at: Time.current)
      redirect_to admin_user_path(@user), notice: "User verified."
    end

    def destroy
      @user = user_scope.find(params[:id])
      @user.destroy!
      redirect_to admin_users_path, notice: "User deleted."
    end

    private

    def user_scope
      student_scope.includes(:university, :campus_posts, :created_events, :sent_messages)
    end

    def student_scope
      User.students_only
    end

    def user_params
      params.require(:user).permit(
        :university_id,
        :email,
        :full_name,
        :age,
        :major,
        :academic_year,
        :semester,
        :bio,
        :avatar_url,
        :role,
        :trust_score,
        :onboarding_completed,
        photo_urls: [],
        interests: []
      )
    end

    def normalized_user_params
      attrs = user_params.to_h
      attrs["photo_urls"] = Array(attrs["photo_urls"]).flat_map { |value| value.to_s.split("\n") }.map(&:strip).reject(&:blank?)
      attrs["interests"] = Array(attrs["interests"]).flat_map { |value| value.to_s.split(",") }.map(&:strip).reject(&:blank?)
      attrs
    end
  end
end
