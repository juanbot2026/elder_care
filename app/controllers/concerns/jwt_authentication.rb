# frozen_string_literal: true

module JwtAuthentication
  extend ActiveSupport::Concern

  included do
    before_action :authenticate_user!
    attr_reader :current_user
  end

  private

  def authenticate_user!
    token = extract_token_from_header

    if token
      begin
        payload = JWT.decode(token, ENV.fetch("JWT_SECRET_KEY", "dev_secret_key"), true, algorithm: "HS256").first
        @current_user = User.find_by(id: payload["user_id"])

        render json: { error: "User not found" }, status: :unauthorized if @current_user.nil?
      rescue JWT::DecodeError => e
        render json: { error: "Invalid token: #{e.message}" }, status: :unauthorized
      end
    else
      render json: { error: "Authorization token required" }, status: :unauthorized
    end
  end

  def extract_token_from_header
    header = request.headers["Authorization"]
    return nil unless header

    header.split(" ").last if header.start_with?("Bearer ")
  end
end
