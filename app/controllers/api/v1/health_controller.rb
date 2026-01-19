# app/controllers/api/v1/health_controller.rb
module Api
  module V1
    class HealthController < BaseController
      def show
        render json: {
          status: "ok",
          timestamp: Time.current,
          version: "v1",
          database: database_status,
          redis: redis_status
        }
      end

      private

      def database_status
        ActiveRecord::Base.connection.execute("SELECT 1")
        "connected"
      rescue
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
