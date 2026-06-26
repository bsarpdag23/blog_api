class CommentsController < ApplicationController
  # 🛡️ Yorum yazmak için giriş yapılmış olması şart. 
  before_action :authorize_request, except: [:index]
  before_action :set_post

  # 🌐 GET /posts/:post_id/comments
  def index
    # Eğer yorumlarda beğeni (like) sistemi henüz veritabanında yoksa, 
    # hata almamak için şimdilik .includes(:user) şeklinde de bırakabilirsin.
    @comments = @post.comments.includes(:user).order(created_at: :asc)
    
    render json: @comments.map { |comment| format_comment(comment) }, status: :ok
  end

  # 📝 POST /posts/:post_id/comments
  def create
    @comment = Comment.new(comment_params)
    
    # 🚀 Projedeki kimlik doğrulama sistemine göre @current_user veya current_user seçimi:
    @comment.user = defined?(@current_user) ? @current_user : current_user
    @comment.post_id = params[:post_id]

    if @comment.save
      # 🚀 SAYAÇ KİLİTLENMESİNİ BİTİREN AN:
      current_comments_count = Comment.where(post_id: @comment.post_id).count

      # Sorun çıkaran format_comment veya harici metodları tamamen bypass ederek 
      # saf, temiz ve hatasız bir JSON çıktısı veriyoruz:
      render json: {
        id: @comment.id,
        body: @comment.body,
        created_at: @comment.created_at,
        post_id: @comment.post_id,
        user: { 
          id: @comment.user&.id, 
          username: @comment.user&.username || "kullanıcı" 
        },
        comments_count: current_comments_count
      }, status: :created
    else
      render json: @comment.errors, status: :unprocessable_entity
    end
  end

  private

  def comment_params
    params.permit(:body)
  end

  # 🔍 İlgili gönderiyi (Post) bulur
  def set_post
    @post = Post.find(params[:post_id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Yorum yapılmak istenen gönderi bulunamadı!' }, status: :not_found
  end

  # 🎨 JSON çıktısını frontend için biçimlendiren yardımcı metot
  def format_comment(comment)
    {
      id: comment.id,
      body: comment.body,
      created_at: comment.created_at,
      author: {
        id: comment.user&.id,
        username: comment.user&.username || "kullanıcı"
      },
      # 🚀 Eğer Comment modelinde 'likes' ilişkisi yoksa hata vermemesi için güvenli fallback ekledik:
      likes_count: comment.respond_to?(:likes) ? comment.likes.count : 0
    }
  end
end