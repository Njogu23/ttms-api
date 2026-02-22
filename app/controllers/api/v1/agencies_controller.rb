# app/controllers/api/v1/agencies_controller.rb
module Api
    module V1
      class AgenciesController < BaseController
        before_action :set_agency
  
        def show
          render json: AgencyBlueprint.render(@agency, view: :with_stats)
        end
  
        def update
          authorize @agency  # Pundit — only admins can update agency settings
  
          if @agency.update(agency_params)
            render json: AgencyBlueprint.render(@agency, view: :with_stats)
          else
            render json: { errors: @agency.errors.full_messages }, status: :unprocessable_entity
          end
        end
  
        private
  
        def set_agency
          # Agents can only ever see their own agency — no ID needed in URL
          @agency = current_agency
        end
  
        def agency_params
          params.require(:agency).permit(:name)
          # Subdomain changes are dangerous — handle separately with extra validation
          # Status changes happen via Stripe webhooks — not user-editable
        end
      end
    end
  end