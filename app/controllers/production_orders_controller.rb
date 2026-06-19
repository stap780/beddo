class ProductionOrdersController < ApplicationController
  before_action :set_production_order, only: %i[show download_summary download_detail send_email]

  def index
    @production_orders = ProductionOrder.recent.includes(:user).paginate(page: params[:page], per_page: 25)
  end

  def show
  end

  def create
    ProductionOrderBuilderJob.perform_later(Current.user.id, manual: true)
    redirect_to production_orders_path, notice: "Формирование заявки на производство поставлено в очередь"
  end

  def download_summary
    redirect_to rails_blob_path(@production_order.summary_file, disposition: "attachment") if @production_order.summary_file.attached?
  end

  def download_detail
    redirect_to rails_blob_path(@production_order.detail_file, disposition: "attachment") if @production_order.detail_file.attached?
  end

  def send_email
    ProductionOrderMailerJob.perform_later(@production_order.id)
    redirect_to @production_order, notice: "Отправка заявки поставлена в очередь"
  end

  private

  def set_production_order
    @production_order = ProductionOrder.find(params[:id])
  end
end
