# app/controllers/api/v1/health_controller.rb
module Api
  module V1
    class HealthController < BaseController
      skip_before_action :authenticate_user!
      skip_before_action :set_current_tenant

      before_action :try_set_current_tenant

      def show
        render json: {
          status: "ok",
          timestamp: Time.current,
          version: "v1",
          authenticated: Current.user.present?,
          agency: Current.agency&.subdomain,
          database: database_status,
          redis: redis_status
        }
      end

      private

      def try_set_current_tenant
        token = request.headers["Authorization"]&.split(" ")&.last
        return unless token

        payload = decode_jwt(token)
        return unless payload

        # Check if token has been revoked (logout adds it to denylist)
        return if JwtDenylist.exists?(jti: payload["jti"])

        user = User.find_by(id: payload["sub"])
        return unless user

        Current.user = user
        Current.agency = user.agency
      end

      def decode_jwt(token)
        JWT.decode(
          token,
          Rails.application.credentials.devise_jwt_secret_key!,
          true,
          algorithms: [ "HS256" ]
        ).first
      rescue JWT::DecodeError
        nil
      end

      def database_status
        ActiveRecord::Base.connection.execute("SELECT 1")
        "connected"
      rescue StandardError => e
        Rails.logger.error("Database error: #{e.message}")
        "disconnected"
      end

      def redis_status
        result = Sidekiq.redis { |conn| conn.ping }
        result == "PONG" ? "connected" : "disconnected"
      rescue StandardError => e
        Rails.logger.error("Redis error: #{e.message}")
        "disconnected"
      end
    end
  end
end
