# app/controllers/api/v1/health_controller.rb

module Api
  module V1
    # HealthController provides a health check endpoint for the API.
    # This endpoint is typically used by monitoring tools, load balancers,
    # or developers to verify that the application and its dependencies
    # (database, Redis, authentication) are working correctly.
    class HealthController < BaseController
      # Skip authentication so the health endpoint can be accessed
      # even when the user is not logged in.
      skip_before_action :authenticate_user!

      # Skip the default tenant setup that normally runs in BaseController.
      # A health check should work even without tenant context.
      skip_before_action :set_current_tenant

      # However, if a JWT token is provided, attempt to identify
      # the current user and tenant. This is optional.
      before_action :try_set_current_tenant


      # GET /api/v1/health
      #
      # Main health endpoint that returns a JSON payload containing
      # system status information and dependency checks.
      def show
        render json: {

          # Indicates the API itself is reachable and running
          status: "ok",

          # Current server timestamp (useful for monitoring/logging)
          timestamp: Time.current,

          # API version identifier
          version: "v1",

          # Returns true if a valid JWT token was provided
          # and Current.user was successfully set
          authenticated: Current.user.present?,

          # Shows the tenant/agency subdomain if available
          # Safe navigation (&.) prevents errors if agency is nil
          agency: Current.agency&.subdomain,

          # Runs a database connectivity check
          database: database_status,

          # Runs a Redis connectivity check (used by Sidekiq)
          redis: redis_status
        }
      end


      private


      # Attempts to identify the current user and tenant from a JWT token.
      #
      # This method:
      # 1. Extracts the JWT token from the Authorization header
      # 2. Decodes the token
      # 3. Checks if the token has been revoked
      # 4. Loads the user and assigns request-scoped variables
      def try_set_current_tenant
        # Extract token from header:
        # Authorization: Bearer <jwt_token>
        token = request.headers["Authorization"]&.split(" ")&.last

        # Stop if no token was provided
        return unless token

        # Decode the JWT token to get its payload
        payload = decode_jwt(token)

        # Stop if the token could not be decoded
        return unless payload

        # Check if the token has been revoked.
        # When users logout, their JWT ID (jti) is stored
        # in the JwtDenylist table to invalidate the token.
        return if JwtDenylist.exists?(jti: payload["jti"])

        # Find the user using the subject (sub) field from the token payload
        user = User.unscoped.find_by(id: payload["sub"])

        # Stop if the user does not exist
        return unless user

        # Store the authenticated user in a thread-safe Current object.
        # This allows the user to be accessed anywhere during this request.
        Current.user = user

        # Assign the tenant/agency associated with the user.
        # This supports multi-tenant applications.
        Current.agency = user.agency
      end


      # Decodes a JWT token using the application's secret key.
      #
      # Returns the decoded payload if successful,
      # otherwise returns nil if the token is invalid.
      def decode_jwt(token)
        JWT.decode(
          token,

          # Secret key used to sign and verify the JWT
          Rails.application.credentials.devise_jwt_secret_key!,

          # Enable signature verification
          true,

          # Specify the allowed encryption algorithm
          algorithms: [ "HS256" ]
        ).first

      # If decoding fails (invalid token, expired, tampered)
      # return nil instead of raising an exception.
      rescue JWT::DecodeError
        nil
      end


      # Checks whether the application can communicate with the database.
      #
      # Runs a simple query that should always succeed if the database
      # connection is working.
      def database_status
        ActiveRecord::Base.connection.execute("SELECT 1")

        # If the query succeeds, the database is connected
        "connected"

      # If any error occurs (connection failure, timeout, etc.)
      # log the error and return a failure status.
      rescue StandardError => e
        Rails.logger.error("Database error: #{e.message}")
        "disconnected"
      end


      # Checks whether Redis (used by Sidekiq for background jobs)
      # is reachable and responding.
      def redis_status
        # Send a ping command to Redis
        result = Sidekiq.redis { |conn| conn.ping }

        # Redis responds with "PONG" if healthy
        result == "PONG" ? "connected" : "disconnected"

      # If Redis cannot be reached or errors occur,
      # log the issue and return disconnected status.
      rescue StandardError => e
        Rails.logger.error("Redis error: #{e.message}")
        "disconnected"
      end
    end
  end
end
