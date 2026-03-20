module Api
  module V1
    class QuotationsController < BaseController
      before_action :set_quotation, only: [ :show, :update, :destroy, :recalculate ]

      def index
        @quotations = policy_scope(Quotation).order(created_at: :desc)
        render json: QuotationBlueprint.render(@quotations)
      end

      def show
        authorize @quotation
        render json: QuotationBlueprint.render(@quotation, view: :detailed)
      end

      def create
        @quotation = Quotation.new(quotation_params)
        authorize @quotation
        @quotation.save!
        render json: QuotationBlueprint.render(@quotation, view: :detailed), status: :created
      end

      def update
        authorize @quotation
        @quotation.update!(quotation_params)
        render json: QuotationBlueprint.render(@quotation, view: :detailed)
      end

      def destroy
        authorize @quotation
        @quotation.destroy!
        head :no_content
      end

      def recalculate
        authorize @quotation
        QuotationCalculator.new(@quotation).recalculate!
        render json: QuotationBlueprint.render(@quotation.reload, view: :detailed)
      end

      private

      def set_quotation
        @quotation = Quotation.find(params[:id])
      end

      def quotation_params
        params.require(:quotation).permit(
          :title, :client_name, :client_email, :client_phone,
          :group_size, :number_of_rooms,
          :travel_start_date, :travel_end_date,
          :status, :currency, :notes,
          :markup_type, :default_markup_percentage,
          :valid_until
        )
      end
    end
  end
end
