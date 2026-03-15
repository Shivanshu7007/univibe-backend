class UserChannel < ApplicationCable::Channel
  def subscribed
    stream_from self.class.stream_name(current_user.id)
  end

  def self.stream_name(user_id)
    "user:#{user_id}"
  end
end
