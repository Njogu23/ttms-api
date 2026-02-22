module Api
  module V1
    class BaseController < ApplicationController
      include Pundit::Authorization 
      before_action :authenticate_user!
      before_action :set_current_tenant
      
      respond_to :json
      
      rescue_from ActiveRecord::RecordNotFound, with: :not_found
      rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity
      rescue_from Pundit::NotAuthorizedError, with: :forbidden
      
      private
      
      def set_current_tenant
        if current_user
          Current.user = current_user
          Current.agency = current_user.agency
        end
      end
      
      def current_agency
        Current.agency
      end
      
      def not_found(exception)
        render json: { error: exception.message }, status: :not_found
      end
      
      def unprocessable_entity(exception)
        render json: { 
          errors: exception.record.errors.full_messages 
        }, status: :unprocessable_entity
      end

      def forbidden 
        render json: { 
          error: 'You are not authorized to perform this action' 
        }, status: :forbidden
      end
    end
  end
end