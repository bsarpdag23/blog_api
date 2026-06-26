class ChatChannel < ApplicationCable::Channel
  def subscribed
    # İki kullanıcının ID'sini sıralayıp benzersiz ve sabit bir oda adı üretiyoruz
    r_id = params[:receiver_id].to_i
    room_id = [current_user.id, r_id].sort.join('_')
    
    stream_from "chat_room_#{room_id}"
  end

  def unsubscribed
    stop_all_streams
  end

  # İstemci ws.send ile bu metodu tetiklediğinde
  def send_message(data)
    r_id = params[:receiver_id].to_i
    message_body = data.with_indifferent_access['body']

    # 1. Mesajı veritabanına mühürle
    message = current_user.sent_messages.create!(
      receiver_id: r_id,
      body: message_body
    )

    room_id = [current_user.id, r_id].sort.join('_')

    # 2. 🚀 ACTIONCABLE STANDARTI: Tam olarak dinlenen odaya yayını fırlat
    ActionCable.server.broadcast("chat_room_#{room_id}", message)
  end
end