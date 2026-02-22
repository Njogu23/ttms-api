# app/controllers/api/v1/auth/registrations_controller.rb
module Api
  module V1
    module Auth
      class RegistrationsController < Devise::RegistrationsController
        respond_to :json

        # Devise tries to sign_in after registration which requires sessions.
        # We're JWT-only, so we skip that and return the token in the response header instead.
        def create
          build_resource(sign_up_params)

          resource.save
          respond_with(resource)
        end

        private

        def sign_up_params
          params.require(:user).permit(
            :email, :password, :password_confirmation,
            :first_name, :last_name, :role, :agency_id
          )
        end

        def respond_with(resource, _opts = {})
          if resource.persisted?
            # Manually issue JWT token since we bypassed Devise's sign_in
            token = Warden::JWTAuth::UserEncoder.new.call(resource, :user, nil).first
            response.headers["Authorization"] = "Bearer #{token}"

            render json: {
              message: "Signed up successfully",
              user: UserBlueprint.render_as_hash(resource)
            }, status: :created
          else
            render json: {
              message: "Signup failed",
              errors: resource.errors.full_messages
            }, status: :unprocessable_entity
          end
        end
      end
    end
  end
end
