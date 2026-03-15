module ApplicationCable
  class Connection < ActionCable::Connection::Base
    identified_by :current_user

    def connect
      self.current_user = find_verified_user
    end

    private

    def find_verified_user
      token = request.params[:token].presence
      payload = token.present? ? JsonWebToken.decode(token) : nil
      user = payload.present? ? User.find_by(id: payload[:user_id]) : nil

      reject_unauthorized_connection unless user && !user.deactivated?

      user
    end
  end
end
