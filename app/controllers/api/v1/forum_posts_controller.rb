class Api::V1::ForumPostsController < ApplicationController
  def index
    @posts = ForumPost.includes(:user)
                     .order(created_at: :desc)
                     .limit(50)

    # Filter by category if specified
    if params[:category].present?
      @posts = @posts.where(category: params[:category])
    end

    # Search functionality
    if params[:search].present?
      @posts = @posts.where(
        "title ILIKE ? OR content ILIKE ?", 
        "%#{params[:search]}%", 
        "%#{params[:search]}%"
      )
    end

    render_success(
      posts: @posts.map { |post| post_json(post) }
    )
  end

  def show
    @post = ForumPost.includes(:user).find(params[:id])
    render_success(
      post: post_json(@post)
    )
  end

  def create
    @post = test_current_user.forum_posts.build(post_params)

    if @post.save
      # Award points for creating a post
      test_current_user.add_points(10, "Created forum post")

      render_success(
        post: post_json(@post),
        message: "Post created successfully!"
      )
    else
      render_error(@post.errors.full_messages.join(", "))
    end
  end

  def update
    @post = test_current_user.forum_posts.find(params[:id])

    if @post.update(post_params)
      render_success(
        post: post_json(@post),
        message: "Post updated successfully!"
      )
    else
      render_error(@post.errors.full_messages.join(", "))
    end
  end

  def destroy
    @post = test_current_user.forum_posts.find(params[:id])
    @post.destroy

    render_success(
      message: "Post deleted successfully!"
    )
  end

  private

  # Temporary method for testing when authentication is disabled
  def test_current_user
    @test_current_user ||= User.first || User.create!(
      email: 'test@brewquest.ai',
      password: 'password123',
      username: 'Test User',
      location: 'Hanoi, Vietnam',
      preferences: { favorite_styles: ['IPA', 'Stout'] }
    )
  end

  def post_params
    params.require(:post).permit(:title, :content, :category)
  end

  def post_json(post)
    {
      id: post.id,
      title: post.title,
      content: post.content,
      category: post.category,
      created_at: post.created_at,
      user: {
        id: post.user.id,
        username: post.user.username
      },
      replies_count: 0, # Would be calculated if we had replies
      last_reply_at: post.created_at
    }
  end
end 