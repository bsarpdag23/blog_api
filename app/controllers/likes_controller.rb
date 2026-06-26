class LikesController < ApplicationController
  before_action :authorize_request 
  before_action :set_post

  # 📝 POST /posts/:post_id/likes
  def create
    current_user_id = defined?(@current_user) ? @current_user&.id : current_user&.id
    
    # Mükerrer beğeniyi önlemek için kontrol
    @like = @post.likes.find_or_initialize_by(user_id: current_user_id)

    if @like.new_record? && @like.save
      render json: { message: 'Beğenildi', is_liked: true }, status: :created
    else
      render json: { message: 'Zaten beğenilmiş veya hata oluştu' }, status: :ok
    end
  end

  # 🗑️ DELETE /posts/:post_id/likes/:id
  # Kullanıcı tekrar bastığında frontend burayı tetikleyecek!
  def destroy
    current_user_id = defined?(@current_user) ? @current_user&.id : current_user&.id
    @like = @post.likes.find_by(user_id: current_user_id)

    if @like
      @like.destroy
      render json: { message: 'Beğeni geri çekildi', is_liked: false }, status: :ok
    else
      render json: { error: 'Beğeni bulunamadı' }, status: :not_found
    end
  end

  private

  def set_post
    @post = Post.find(params[:post_id])
  end
end