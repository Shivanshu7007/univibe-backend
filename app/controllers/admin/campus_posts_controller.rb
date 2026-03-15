module Admin
  class CampusPostsController < BaseController
    before_action :require_full_admin!

    def index
      @posts = CampusPost.includes(:user).order(published_at: :desc)
    end

    def show
      @post = post_scope.find(params[:id])
    end

    def edit
      @post = post_scope.find(params[:id])
    end

    def update
      @post = post_scope.find(params[:id])

      if @post.update(post_params)
        redirect_to admin_campus_post_path(@post), notice: "Post updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @post = post_scope.find(params[:id])
      @post.destroy!
      redirect_to admin_campus_posts_path, notice: "Post deleted."
    end

    private

    def post_scope
      CampusPost.includes(:user)
    end

    def post_params
      params.require(:campus_post).permit(:body, :tag, :published_at, :likes_count, :comments_count)
    end
  end
end
