module Api
  module V1
    class QuotationItemsController < BaseController
      before_action :set_quotation
      before_action :set_day
      before_action :set_item, only: [ :show, :update, :destroy ]

      def index
        @items = policy_scope(QuotationItem).where(quotation_day: @day).order(:position)
        render json: QuotationItemBlueprint.render(@items)
      end

      def show
        authorize @item
        render json: QuotationItemBlueprint.render(@item)
      end

      def create
        @item = @day.quotation_items.new(item_params)
        authorize @item
        @item.save!
        render json: QuotationItemBlueprint.render(@item), status: :created
      end

      def update
        authorize @item
        @item.update!(item_params)
        render json: QuotationItemBlueprint.render(@item)
      end

      def destroy
        authorize @item
        @item.destroy!
        head :no_content
      end

      private

      def set_quotation
        @quotation = Quotation.find(params[:quotation_id])
      end

      def set_day
        @day = @quotation.quotation_days.find(params[:quotation_day_id])
      end

      def set_item
        @item = @day.quotation_items.find(params[:id])
      end

      def item_params
        params.require(:quotation_item).permit(
          :name, :description, :unit_type, :quantity,
          :unit_cost_cents, :unit_price_cents,
          :notes, :position, :service_id, :rate_id
        )
      end
    end
  end
end
