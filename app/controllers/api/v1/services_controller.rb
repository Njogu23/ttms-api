module Api
  module V1
    class ServicesController < BaseController
      before_action :set_supplier
      before_action :set_service, only: [ :show, :update, :destroy ]

      def index
        @services = policy_scope(Service).where(supplier: @supplier)
        render json: ServiceBlueprint.render(@services)
      end

      def show
        authorize @service
        render json: ServiceBlueprint.render(@service)
      end

      def create
        @service = @supplier.services.new(service_params)
        authorize @service
        @service.save!
        render json: ServiceBlueprint.render(@service), status: :created
      end

      def update
        authorize @service
        @service.update!(service_params)
        render json: ServiceBlueprint.render(@service)
      end

      def destroy
        authorize @service
        @service.destroy!
        head :no_content
      end

      private

      def set_supplier
        @supplier = Supplier.find(params[:supplier_id])
      end

      def set_service
        @service = @supplier.services.find(params[:id])
      end

      def service_params
        params.require(:service).permit(:name, :description, :service_type, :unit_type, :active)
      end
    end
  end
end
