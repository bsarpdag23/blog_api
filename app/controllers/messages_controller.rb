class MessagesController < ApplicationController
  before_action :authorize_request

  # GET /messages
  def index
    receiver_id = params[:receiver_id].to_i

    # SQL string'ini tek satırda ve en güvenli yapıda gönderiyoruz
    query = "(sender_id = :current_id AND receiver_id = :rec_id) OR (sender_id = :rec_id AND receiver_id = :current_id)"
    
    @messages = Message.where(query, current_id: @current_user.id, rec_id: receiver_id).order(created_at: :asc)

    render json: @messages, status: :ok
  end
end