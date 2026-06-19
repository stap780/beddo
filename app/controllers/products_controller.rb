class ProductsController < ApplicationController
  before_action :set_product, only: %i[edit update destroy]

  def index
    @q = Product.ransack(params[:q])
    @q.sorts = "id desc" if @q.sorts.empty?
    @products = @q.result(distinct: true)
      .includes(variants: [:images, { bindings: :bindable }])
      .paginate(page: params[:page], per_page: 100)
  end

  def new
    @product = Product.new(status: "draft")
    @product.variants.build
  end

  def create
    @product = Product.new(product_params)
    if @product.save
      redirect_to edit_product_path(@product), notice: "Товар создан"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    respond_to do |format|
      if @product.update(product_params)
        format.html { redirect_to products_path, notice: t(".success") }
        format.json { render :show, status: :ok, location: @product }
        format.turbo_stream { redirect_to products_path(format: :html), notice: t(".success") }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @product.errors, status: :unprocessable_entity }
      end
    end
  end
  
  def destroy
    @product.destroy
    redirect_to products_path, notice: "Товар удалён"
  end

  private

  def set_product
    @product = Product.includes(variants: [:images, { bindings: :bindable, features: [:property, :characteristic] }]).find(params[:id])
  end

  def product_params
    params.require(:product).permit(
      :title, :status,
      variants_attributes: [
        :id, :sku, :title, :price, :old_price, :vat, :barcode,
        :weight, :package_width, :package_height, :package_length, :_destroy,
        images_attributes: [:id, :file, :url, :main, :position, :_destroy]
      ]
    )
  end
end
