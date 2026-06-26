class Comment < ApplicationRecord
  belongs_to :user
  belongs_to :post

  after_create_commit :broadcast_comment

  private

  def broadcast_comment
    begin
      ActionCable.server.broadcast("comments_pool", {
        post_id: self.post_id,
        comment: {
          id: self.id,
          body: self.body,
          user: { username: self.user&.username || "kullanıcı" }
        },
        # Sayaç hatasını önlemek için doğrudan veritabanı sorgusu atıyoruz
        comments_count: Comment.where(post_id: self.post_id).count
      })
    rescue => e
      Rails.logger.error "ActionCable Broadcast Hatası: #{e.message}"
    end
  end
end