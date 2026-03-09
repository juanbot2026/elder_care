# frozen_string_literal: true

class Api::AuthController < ApplicationController
  def login
    user = User.find_by(email: params[:email])

    if user&.valid_password?(params[:password])
      render json: {
        user: {
          id: user.id,
          email: user.email,
          role: user.role
        },
        token: generate_jwt_token(user)
      }
    else
      render json: { error: "Invalid credentials" }, status: :unauthorized
    end
  end

  def register
    user = User.new(user_params)

    if user.save
      render json: {
        user: {
          id: user.id,
          email: user.email,
          role: user.role
        },
        token: generate_jwt_token(user)
      }, status: :created
    else
      render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation, :role)
  end

  def generate_jwt_token(user)
    payload = {
      user_id: user.id,
      exp: 24.hours.from_now.to_i
    }
    JWT.encode(payload, ENV.fetch("JWT_SECRET_KEY", "dev_secret_key"), "HS256")
  end
end
