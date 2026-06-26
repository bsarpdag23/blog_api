class UsersController < ApplicationController
  before_action :authorize_request

  def index
    # Giriş yapan kullanıcı hariç sistemdeki diğer gerçek kullanıcıları döner
    @users = User.where.not(id: @current_user.id)
    render json: @users.select(:id, :username, :email), status: :ok
  end
end