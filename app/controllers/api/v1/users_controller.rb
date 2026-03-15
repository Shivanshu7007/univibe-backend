module Api
  module V1
    class UsersController < BaseController
      def show
        user = current_user.university.users.find(params[:id])
        render json: user_payload(user)
      end
    end
  end
end
