module Api
  module V1
    class CampusPostCommentsController < BaseController
      before_action :set_campus_post

      def index
        comments = @campus_post.comments.root_level.includes(:user, replies: :user).order(created_at: :desc)
        render json: comments.map { |comment| campus_post_comment_payload(comment) }
      end

      def create
        comment = @campus_post.comments.create!(
          user: current_user,
          parent_id: params[:parent_id],
          body: params.require(:body)
        )

        render json: campus_post_comment_payload(comment), status: :created
      end

      private

      def set_campus_post
        @campus_post = CampusPost.joins(:user)
          .where(users: { university_id: current_user.university_id })
          .find(params[:campus_post_id])
      end
    end
  end
end
