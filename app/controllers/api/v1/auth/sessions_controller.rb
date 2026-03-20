module Api
    module V1
      module Auth
        class SessionsController < Devise::SessionsController
          respond_to :json

          private

          # Called after successful login
          def respond_with(resource, _opts = {})
            render json: {
              message: "Logged in successfully",
              user: UserBlueprint.render_as_hash(resource)
            }, status: :ok
          end

          # Called after logout
          def respond_to_on_destroy(non_navigational_status: :no_content)
            if request.headers["Authorization"].present?
              begin
                # JWT is automatically revoked by devise-jwt
                render json: {
                  message: "Logged out successfully"
                }, status: :ok
              rescue JWT::DecodeError
                render json: {
                  message: "Invalid token"
                }, status: :unauthorized
              end
            else
              render json: {
                message: "No active session"
              }, status: :unauthorized
            end
          end
        end
      end
    end
end
