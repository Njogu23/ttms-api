# app/controllers/api/v1/auth/registrations_controller.rb
module Api
  module V1
    module Auth
      class RegistrationsController < Devise::RegistrationsController
        respond_to :json

        def create
          build_resource(sign_up_params)

          # Never trust the client for role or agency — set server-side
          resource.role = "agent"           # All self-signups are agents by default
          resource.agency_id = signup_agency_id

          resource.save
          respond_with(resource)
        end

        private

        def sign_up_params
          params.require(:user).permit(
            :email, :password, :password_confirmation,
            :first_name, :last_name
          )
        end

        # Resolve agency from subdomain header or param — never raw user input
        def signup_agency_id
          # Option 1: Frontend sends subdomain in a header (recommended)
          subdomain = request.headers["X-Agency-Subdomain"]

          # Option 2: Fallback to query param (e.g. ?subdomain=acme)
          subdomain ||= params[:subdomain]

          Agency.active.find_by!(subdomain: subdomain)&.id
        end

        def respond_with(resource, _opts = {})
          if resource.persisted?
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
