module Api
  module V1
    class SuppliersController < BaseController
      before_action :set_supplier, only: [ :show, :update, :destroy ]

      def index
        @suppliers = policy_scope(Supplier)
        render json: SupplierBlueprint.render(@suppliers)
      end

      def show
        authorize @supplier
        render json: SupplierBlueprint.render(@supplier, view: :with_services)
      end

      def create
        @supplier = Supplier.new(supplier_params)
        authorize @supplier
        @supplier.save!
        render json: SupplierBlueprint.render(@supplier), status: :created
      end

      def update
        authorize @supplier
        @supplier.update!(supplier_params)
        render json: SupplierBlueprint.render(@supplier)
      end

      def destroy
        authorize @supplier
        @supplier.destroy!
        head :no_content
      end

      private

      def set_supplier
        @supplier = Supplier.find(params[:id])
      end

      def supplier_params
        params.require(:supplier).permit(:name, :supplier_type, :contact_email,
                                         :contact_phone, :location, :notes, :active)
      end
    end
  end
end
