module Api
  module V1
    class CampusPostLikesController < BaseController
      before_action :set_campus_post

      def index
        likes = @campus_post.likes.includes(:user).order(created_at: :desc)
        render json: likes.map { |like| campus_post_like_payload(like) }
      end

      def create
        existing_like = @campus_post.likes.find_by(user_id: current_user.id)

        if existing_like
          existing_like.destroy!
        else
          @campus_post.likes.create!(user: current_user)
        end

        @campus_post.reload
        render json: campus_post_payload(@campus_post)
      end

      private

      def set_campus_post
        @campus_post = CampusPost.joins(:user)
          .where(users: { university_id: current_user.university_id })
          .find(params[:campus_post_id] || params[:id])
      end
    end
  end
end
