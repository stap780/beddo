class CharacteristicsController < ApplicationController
  include ActionView::RecordIdentifier

  before_action :set_property
  before_action :set_characteristic, only: %i[edit update destroy]

  def new
    @characteristic = @property.characteristics.build
    respond_to do |format|
      format.turbo_stream
      format.html
    end
  end

  def create
    @characteristic = @property.characteristics.build(characteristic_params)

    respond_to do |format|
      if @characteristic.save
        flash.now[:success] = "Значение добавлено"
        format.turbo_stream do
          render turbo_stream: turbo_close_offcanvas_flash + [
            turbo_stream.append(
              "property_characteristics",
              partial: "characteristics/characteristic",
              locals: { characteristic: @characteristic, property: @property }
            )
          ]
        end
        format.html { redirect_to property_path(@property), notice: "Значение добавлено" }
      else
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  def edit; end

  def update
    respond_to do |format|
      if @characteristic.update(characteristic_params)
        flash.now[:success] = "Значение обновлено"
        format.turbo_stream do
          render turbo_stream: turbo_close_offcanvas_flash + [
            turbo_stream.replace(
              dom_id(@characteristic),
              partial: "characteristics/characteristic",
              locals: { characteristic: @characteristic, property: @property }
            )
          ]
        end
        format.html { redirect_to property_path(@property), notice: "Значение обновлено" }
      else
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @characteristic.destroy if @characteristic.persisted?

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to @property.persisted? ? @property : properties_path, notice: "Значение удалено" }
    end
  end

  def search
    results = if params[:title].present? && params[:property_id].present?
      Characteristic.where(property_id: params[:property_id])
                    .where("title ILIKE ?", "%#{params[:title]}%")
                    .limit(20)
                    .map { |characteristic| { title: characteristic.title, id: characteristic.id } }
    else
      []
    end

    render json: results
  end

  private

  def set_property
    @property = params[:property_id].present? ? Property.find(params[:property_id]) : Property.new
  end

  def set_characteristic
    @characteristic = @property.characteristics.find(params[:id])
    @characteristic_dom_id = dom_id(@characteristic)
  rescue ActiveRecord::RecordNotFound
    @characteristic = Characteristic.new(id: params[:id])
    @characteristic_dom_id = "characteristic_#{params[:id]}"
  end

  def characteristic_params
    params.require(:characteristic).permit(:title)
  end
end
