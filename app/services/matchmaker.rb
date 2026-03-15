class Matchmaker
  def initialize(actor:, target:)
    @actor = actor
    @target = target
  end

  attr_reader :actor, :target

  def call
    return nil unless reciprocal_like?

    user_a, user_b = [actor, target].sort_by(&:id)

    Match.find_or_create_by!(user_a:, user_b:) do |match|
      match.status = "active"
      match.matched_at = Time.current
    end.tap do |match|
      match.create_conversation! unless match.conversation
    end
  end

  private

  def reciprocal_like?
    Swipe.exists?(actor: target, target: actor, direction: %w[like super_like])
  end
end
