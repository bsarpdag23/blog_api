class AuthenticationController < ApplicationController
  # Kayıt ve giriş yaparken ortada henüz bir bilet olamaz, o yüzden kilidi bu iki metot için açıyoruz:
  before_action :authorize_request, except: [:login, :register]

  # 📝 POST /auth/register
  def register
    @user = User.new(user_params)
    if @user.save
      token = encode_token(user_id: @user.id)
      # 🚀 id: @user.id bilgisini ekledik
      render json: { token: token, id: @user.id, username: @user.username, email: @user.email }, status: :created
    else
      render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # 🔑 POST /auth/login
  def login
    @user = User.find_by(email: params[:email])
    
    # 'authenticate' metodu bcrypt sayesinde gelir, şifreyi DB'deki hash ile karşılaştırır
    if @user&.authenticate(params[:password])
      token = encode_token(user_id: @user.id)
      # 🚀 id: @user.id bilgisini ekledik
      render json: { token: token, id: @user.id, username: @user.username, email: @user.email }, status: :ok
    else
      render json: { error: 'E-posta veya şifre hatalı!' }, status: :unauthorized
    end
  end

  private

  def user_params
    params.permit(:username, :email, :password, :password_confirmation)
  end
end