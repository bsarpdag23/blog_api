class CommentsChannel < ApplicationCable::Channel
  def subscribed
    # Tüm kullanıcılar aynı meydan akışını dinlediği için genel bir havuz açıyoruz
    stream_from "comments_pool"
  end

  def unsubscribed
    # Herhangi bir temizliğe gerek yok
  end
end