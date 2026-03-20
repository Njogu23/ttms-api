module Api
  module V1
    class QuotationDaysController < BaseController
      before_action :set_quotation
      before_action :set_day, only: [ :show, :update, :destroy ]

      def index
        @days = policy_scope(QuotationDay).where(quotation: @quotation).order(:day_number)
        render json: QuotationDayBlueprint.render(@days, view: :with_items)
      end

      def show
        authorize @day
        render json: QuotationDayBlueprint.render(@day, view: :with_items)
      end

      def create
        @day = @quotation.quotation_days.new(day_params)
        authorize @day
        @day.save!
        render json: QuotationDayBlueprint.render(@day, view: :with_items), status: :created
      end

      def update
        authorize @day
        @day.update!(day_params)
        render json: QuotationDayBlueprint.render(@day, view: :with_items)
      end

      def destroy
        authorize @day
        @day.destroy!
        head :no_content
      end

      private

      def set_quotation
        @quotation = Quotation.find(params[:quotation_id])
      end

      def set_day
        @day = @quotation.quotation_days.find(params[:id])
      end

      def day_params
        params.require(:quotation_day).permit(:day_number, :title, :description, :position)
      end
    end
  end
end
