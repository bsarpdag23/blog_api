class PostsController < ApplicationController
  # 🛡️ Gönderi oluştururken mutlaka giriş yapılmış olmalı.
  # Ancak gönderileri listelemek (index) ve detayına bakmak (show) için giriş zorunlu değil (herkes görebilir).
  before_action :authorize_request, except: [:index, :show]

  # 🌐 GET /posts
  # Tüm gönderileri en yeni üstte olacak şekilde, yazarı (user), yorumları ve beğenileriyle birlikte getirir.
  def index
  @posts = Post.includes(:user, comments: :user).order(created_at: :desc)
  
  posts_with_counts = @posts.map do |post|
    # post.content ve post.title gibi tüm orijinal alanları eksiksiz koruyoruz
    post.as_json(include: {
      user: { only: [:id, :username] },
      comments: { include: { user: { only: [:id, :username] } } }
    }).merge({
      # Sayaçları güvenli isimlerle enjekte ediyoruz
      likes_count: post.respond_to?(:likes) ? post.likes.count : (post.respond_to?(:post_likes) ? post.post_likes.count : 0),
      comments_count: post.comments.count
    })
  end

  render json: posts_with_counts, status: :ok
end

  # 🔍 GET /posts/:id
  def show
    @post = Post.find(params[:id])
    render json: format_post(@post), status: :ok
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Gönderi bulunamadı!' }, status: :not_found
  end

  # 📝 POST /posts
  def create
    # Gönderiyi doğrudan giriş yapmış olan @current_user üzerinden oluşturuyoruz
    @post = @current_user.posts.build(post_params)

    if @post.save
      render json: format_post(@post), status: :created
    else
      render json: { errors: @post.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def post_params
    params.permit(:title, :content)
  end

  # 🎨 JSON çıktısını frontend (React) için güzelleştiren yardımcı metot
  def format_post(post)
    {
      id: post.id,
      title: post.title,
      content: post.content,
      created_at: post.created_at,
      author: {
        id: post.user.id,
        username: post.user.username
      },
      likes_count: post.likes.count,
      comments_count: post.comments.count
    }
  end
end