class ApplicationController < ActionController::API
  SECRET_KEY = Rails.application.secret_key_base

  # 🛡️ Gelen isteklerdeki JWT biletini kontrol eden emniyet kilidi
 def authorize_request
    header = request.headers['Authorization']
    header = header.split(' ').last if header
    
    begin
      @decoded = JWT.decode(header, SECRET_KEY)[0]
      @current_user = User.find(@decoded['user_id'])
    rescue ActiveRecord::RecordNotFound, JWT::DecodeError
      # 🚀 Sadece düz temiz bir JSON objesi dönüyoruz:
      render json: { errors: ['Yetkisiz erişim! Lütfen giriş yapın.'] }, status: :unauthorized
    end
  end

  # 🎟️ Giriş yapan kullanıcıya dijital bilet (token) üreten metot
  def encode_token(payload, exp = 24.hours.from_now)
    payload[:exp] = exp.to_i
    JWT.encode(payload, SECRET_KEY)
  end
  # Projedeki diğer tüm controller'lar (LikesController, PostsController vb.) 
  # düz "current_user" yazdığında burası tetiklenecek ve hafızadaki @current_user'ı teslim edecek.
  def current_user
    @current_user
  end
end