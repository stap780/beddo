class VarbindsController < ApplicationController
  include ActionView::RecordIdentifier

  before_action :set_product
  before_action :set_variant
  before_action :set_varbind, only: %i[edit update destroy]

  def new
    if @variant.bindings.any?
      redirect_to product_variant_path(@product, @variant), alert: "У варианта уже есть привязка к магазину"
      return
    end

    @varbind = @variant.bindings.build
  end

  def create
    @varbind = @variant.bindings.build(varbind_params)

    respond_to do |format|
      if @varbind.save
        flash.now[:success] = "Привязка создана"
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.replace(
              dom_id(@variant, :bindings),
              partial: "varbinds/index",
              locals: { product: @product, variant: @variant.reload }
            ),
            render_turbo_flash
          ]
        end
        format.html { redirect_to edit_product_path(@product), notice: "Привязка создана" }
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
      if @varbind.update(varbind_params)
        flash.now[:success] = "Привязка обновлена"
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.replace(
              dom_id(@variant, dom_id(@varbind)),
              partial: "varbinds/varbind",
              locals: { varbind: @varbind, product: @product, variant: @variant }
            ),
            render_turbo_flash
          ]
        end
        format.html { redirect_to edit_product_path(@product), notice: "Привязка обновлена" }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.turbo_stream { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @varbind.destroy
    flash.now[:success] = "Привязка удалена"

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.replace(
            dom_id(@variant, :bindings),
            partial: "varbinds/index",
            locals: { product: @product, variant: @variant.reload }
          ),
          render_turbo_flash
        ]
      end
      format.html { redirect_to edit_product_path(@product), notice: "Привязка удалена" }
    end
  end

  private

  def set_product
    @product = Product.find(params[:product_id])
  end

  def set_variant
    @variant = @product.variants.find(params[:variant_id])
  end

  def set_varbind
    @varbind = @variant.bindings.find(params[:id])
  end

  def varbind_params
    permitted = params.require(:varbind).permit(:bindable_type, :bindable_id, :value, :account_ref)
    if permitted[:account_ref].present?
      type, id = permitted[:account_ref].split(":", 2)
      permitted[:bindable_type] = type
      permitted[:bindable_id] = id
    end
    permitted.except(:account_ref)
  end
end
