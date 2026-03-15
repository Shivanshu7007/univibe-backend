class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
  rescue_from ActiveRecord::RecordInvalid, with: :render_unprocessable_entity

  private

  def render_not_found(exception)
    render json: { error: exception.message }, status: :not_found
  end

  def render_unprocessable_entity(exception)
    record = exception.respond_to?(:record) ? exception.record : nil
    render json: { error: exception.message, details: record&.errors&.to_hash || {} }, status: :unprocessable_entity
  end
end
