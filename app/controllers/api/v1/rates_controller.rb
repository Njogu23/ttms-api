module Api
  module V1
    class RatesController < BaseController
      before_action :set_supplier
      before_action :set_service
      before_action :set_rate, only: [ :show, :update, :destroy ]

      def index
        @rates = policy_scope(Rate).where(service: @service)
        render json: RateBlueprint.render(@rates)
      end

      def show
        authorize @rate
        render json: RateBlueprint.render(@rate)
      end

      def create
        @rate = @service.rates.new(rate_params)
        authorize @rate
        @rate.save!
        render json: RateBlueprint.render(@rate), status: :created
      end

      def update
        authorize @rate
        @rate.update!(rate_params)
        render json: RateBlueprint.render(@rate)
      end

      def destroy
        authorize @rate
        @rate.destroy!
        head :no_content
      end

      private

      def set_supplier
        @supplier = Supplier.find(params[:supplier_id])
      end

      def set_service
        @service = @supplier.services.find(params[:service_id])
      end

      def set_rate
        @rate = @service.rates.find(params[:id])
      end

      def rate_params
        params.require(:rate).permit(:amount_cents, :currency, :season_name,
                                     :valid_from, :valid_to, :pax_tier_min,
                                     :pax_tier_max, :resident)
      end
    end
  end
end
