class CatalogImportReviewsController < ApplicationController
  before_action :set_review, only: %i[attach create_product destroy]

  def index
    @reviews = CatalogImportReview.order(created_at: :desc).paginate(page: params[:page], per_page: 25)
    @products = Product.order(:title).limit(500)
  end

  def attach
    product = Product.find(params[:product_id])
    MarketplaceCatalog::ReviewResolver.attach!(review: @review, product: product)
    redirect_to catalog_import_reviews_path, notice: "Вариант привязан к товару"
  end

  def create_product
    MarketplaceCatalog::ReviewResolver.create_product!(review: @review, title: params[:title])
    redirect_to catalog_import_reviews_path, notice: "Создан новый товар и вариант"
  end

  def destroy
    @review.destroy!
    redirect_to catalog_import_reviews_path, notice: "Позиция удалена из очереди"
  end

  private

  def set_review
    @review = CatalogImportReview.find(params[:id])
  end
end
