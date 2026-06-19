class PropertiesController < ApplicationController
  include ActionView::RecordIdentifier

  before_action :set_property, only: %i[show edit update destroy]

  def index
    @properties = Property.includes(:characteristics).order(:id)
  end

  def show
    @search = @property.characteristics.ransack(params[:q])
    @search.sorts = "title asc" if @search.sorts.empty?
    @characteristics = @search.result(distinct: true).paginate(page: params[:page], per_page: 100)
  end

  def new
    @property = Property.new
    @property.characteristics.build
  end

  def create
    @property = Property.new(property_params)

    respond_to do |format|
      if @property.save
        flash.now[:success] = "Параметр создан"
        format.turbo_stream do
          render turbo_stream: turbo_close_offcanvas_flash + [
            turbo_stream.append(
              "properties",
              partial: "properties/property",
              locals: { property: @property }
            )
          ]
        end
        format.html { redirect_to property_url(@property), notice: "Параметр создан" }
      else
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  def edit; end

  def update
    respond_to do |format|
      if @property.update(property_params)
        flash.now[:success] = "Параметр обновлён"
        format.turbo_stream do
          render turbo_stream: turbo_close_offcanvas_flash + [
            turbo_stream.replace(
              dom_id(@property),
              partial: "properties/property",
              locals: { property: @property }
            )
          ]
        end
        format.html { redirect_to property_url(@property), notice: "Параметр обновлён" }
      else
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    destroyed = @property.destroy
    flash.now[destroyed ? :success : :notice] = destroyed ? "Параметр удалён" : @property.errors.full_messages.join(" ")

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          (turbo_stream.remove(dom_id(@property)) if destroyed),
          render_turbo_flash
        ].compact
      end
      format.html { redirect_to properties_path, notice: "Параметр удалён" }
    end
  end

  def characteristics
    @turbo_frame_id = params[:turbo_frame_id]
    property_id = params[:property_id]
    featureable_type = params[:featureable_type].presence || "Product"

    return head :bad_request if @turbo_frame_id.blank?

    @featureable = if params[:product_id].present? && params[:variant_id].present?
      Product.find(params[:product_id]).variants.find(params[:variant_id])
    elsif params[:product_id].present?
      Product.find(params[:product_id])
    else
      featureable_type.constantize.new
    end

    feature_id_str = @turbo_frame_id.delete_prefix("characteristic_").delete_prefix("feature_")
    if @featureable.persisted? && feature_id_str.match?(/\A\d+\z/) && feature_id_str.to_i.positive?
      @feature = @featureable.features.find_by(id: feature_id_str.to_i)
    end
    @feature ||= @featureable.features.build
    @feature.id = feature_id_str unless @feature.persisted?
    @feature.characteristic_id = nil

    if property_id.present?
      @feature.property = Property.find(property_id)
      @feature.property_id = property_id
    else
      @feature.property = nil
      @feature.property_id = nil
    end

    respond_to do |format|
      format.html
      format.turbo_stream
    end
  end

  def search
    results = if params[:title].present?
      Property.where("title ILIKE ?", "%#{params[:title]}%")
              .limit(20)
              .map { |property| { title: property.title, id: property.id } }
    else
      []
    end

    render json: results
  end

  private

  def set_property
    @property = Property.find(params[:id])
  end

  def property_params
    params.require(:property).permit(:title, characteristics_attributes: [:id, :title])
  end
end
