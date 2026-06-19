class OrdersController < ApplicationController
  def index
    @q = Order.ransack(params[:q])
    @orders = @q.result(distinct: true).includes(:order_items, :ozon, :wb).order(created_at: :desc).paginate(page: params[:page], per_page: 25)
  end

  def show
    @order = Order.includes(order_items: :variant).find(params[:id])
  end

  def sync_ozon
    Ozon.find_each do |ozon|
      OzonApi::OrdersSyncJob.perform_later(ozon.id)
    end
    redirect_to orders_path, notice: "Синхронизация заказов Ozon поставлена в очередь"
  end

  def sync_wb
    Wb.find_each do |wb|
      WbApi::OrdersSyncJob.perform_later(wb.id)
    end
    redirect_to orders_path, notice: "Синхронизация заказов WB поставлена в очередь"
  end
end
