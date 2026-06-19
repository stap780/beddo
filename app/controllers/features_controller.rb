class FeaturesController < ApplicationController
  include ActionView::RecordIdentifier

  before_action :set_featureable
  before_action :set_feature, only: %i[destroy update_characteristics]

  def new
    @feature = @featureable.features.build
    respond_to(&:turbo_stream)
  end

  def destroy
    @feature.destroy if @feature.persisted?
    flash.now[:success] = "Характеристика удалена"

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.remove(@feature_dom_id),
          render_turbo_flash
        ]
      end
      format.html { redirect_to edit_product_path(@featureable.product), notice: "Характеристика удалена" }
    end
  end

  def update_characteristics
    if params[:property_id].present?
      @feature.property_id = params[:property_id].to_i
      @feature.characteristic_id = nil
      @feature.property = Property.find(@feature.property_id)
    end

    respond_to(&:turbo_stream)
  end

  private

  def set_featureable
    @featureable = Product.find(params[:product_id]).variants.find(params[:variant_id])
  end

  def set_feature
    @feature =
      if params[:id].to_s.match?(/\A\d+\z/) && @featureable.features.exists?(params[:id])
        @featureable.features.find(params[:id])
      else
        Feature.new(id: params[:id])
      end
    @feature_dom_id = "feature_#{turbo_id_for(@feature)}"
  end
end
