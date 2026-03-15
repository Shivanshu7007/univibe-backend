module Api
  module V1
    class CampusPostsController < BaseController
      def index
        posts = CampusPost.includes(:user, :likes, image_attachment: :blob)
          .where(user: { university_id: current_user.university_id })
          .order(likes_count: :desc, comments_count: :desc, published_at: :desc)
        render json: posts.map { |post| campus_post_payload(post) }
      end

      def create
        post = current_user.campus_posts.create!(
          body: params[:body].to_s.strip.presence,
          tag: params[:tag].presence || "Campus Life",
          published_at: Time.current
        )

        post.image.attach(params[:image]) if params[:image].present?

        render json: campus_post_payload(post.reload), status: :created
      end
    end
  end
end
