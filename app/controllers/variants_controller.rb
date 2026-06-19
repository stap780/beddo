class VariantsController < ApplicationController
  include ActionView::RecordIdentifier

  before_action :set_product
  before_action :set_variant, only: %i[show images features edit update destroy copy]

  def show
  end

  def images
  end

  def features
  end

  def copy
    @copy = VariantCopier.call(variant: @variant)
    flash.now[:success] = "Вариант скопирован"

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.append(
            dom_id(@product, :variants),
            partial: "variants/variant",
            locals: { variant: @copy, product: @product }
          ),
          render_turbo_flash
        ]
      end
      format.html { redirect_to edit_product_path(@product), notice: "Вариант скопирован" }
    end
  end

  def new
    @variant = @product.variants.build(vat: 0)
  end

  def create
    @variant = @product.variants.build(variant_params)

    respond_to do |format|
      if @variant.save
        flash.now[:success] = "Вариант добавлен"
        format.turbo_stream do
          render turbo_stream: turbo_close_offcanvas_flash + [
            turbo_stream.append(
              dom_id(@product, :variants),
              partial: "variants/variant",
              locals: { variant: @variant, product: @product }
            )
          ]
        end
        format.html { redirect_to edit_product_path(@product), notice: "Вариант добавлен" }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.turbo_stream { render :new, status: :unprocessable_entity }
      end
    end
  end

  def edit
  end

  def update
    respond_to do |format|
      if @variant.update(variant_params)
        flash.now[:success] = "Вариант обновлён"
        format.turbo_stream do
          render turbo_stream: turbo_close_offcanvas_flash + [
            turbo_stream.replace(
              dom_id(@product, dom_id(@variant)),
              partial: "variants/variant",
              locals: { variant: @variant, product: @product }
            )
          ]
        end
        format.html { redirect_to edit_product_path(@product), notice: "Вариант обновлён" }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.turbo_stream { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    destroyed = @variant.destroy
    flash.now[destroyed ? :success : :notice] = destroyed ? "Вариант удалён" : @variant.errors.full_messages.join(" ")

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          (turbo_stream.remove(dom_id(@product, dom_id(@variant))) if destroyed),
          render_turbo_flash
        ].compact
      end
      format.html { redirect_to edit_product_path(@product), notice: "Вариант удалён" }
    end
  end

  private

  def set_product
    @product = Product.find(params[:product_id])
  end

  def set_variant
    @variant = @product.variants.find(params[:id])
  end

  def variant_params
    params.require(:variant).permit(
      :sku, :title, :price, :old_price, :vat, :barcode,
      :weight, :package_width, :package_height, :package_length,
      features_attributes: [:id, :property_id, :characteristic_id, :_destroy]
    )
  end
end
