module ApplicationCable
  class Connection < ActionCable::Connection::Base
    identified_by :current_user

    def connect
      self.current_user = find_verified_user
    end

    private

    def find_verified_user
      # React bağlanırken token bilgisini URL parametresi olarak gönderecek: ws://localhost:3000/cable?token=...
      token = request.params[:token]
      secret_key = Rails.application.secret_key_base
      
      begin
        decoded = JWT.decode(token, secret_key)[0]
        if verified_user = User.find(decoded['user_id'])
          verified_user
        else
          reject_unauthorized_connection
        end
      rescue
        reject_unauthorized_connection
      end
    end
  end
end