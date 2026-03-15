module Api
  module V1
    class ProfilesController < BaseController
      def show
        render json: user_payload(current_user)
      end

      def update
        current_user.profile_image.attach(params[:profile_image]) if params[:profile_image].present?
        current_user.update!(profile_params.merge(last_active_at: Time.current))
        render json: user_payload(current_user)
      end

      def deactivate
        current_user.update!(account_status: :deactivated)
        head :no_content
      end

      def register_push_token
        current_user.register_expo_push_token!(params.require(:expo_push_token))
        head :no_content
      end

      def unregister_push_token
        current_user.unregister_expo_push_token!(params.require(:expo_push_token))
        head :no_content
      end

      def destroy
        current_user.destroy!
        head :no_content
      end

      private

      def profile_params
        params.permit(
          :full_name,
          :age,
          :date_of_birth,
          :major,
          :degree_name,
          :academic_year,
          :semester,
          :bio,
          :avatar_url,
          :onboarding_completed,
          :prefer_same_degree,
          :prefer_same_year,
          :prefer_same_semester,
          :show_active_status,
          :show_me_on_campus,
          photo_urls: [],
          interests: []
        )
      end
    end
  end
end
