class DashboardController < ApplicationController
  def show
    @products_count = Product.count
    @variants_count = Variant.count
    @new_orders_count = Order.available_for_production.count
    @production_orders_count = ProductionOrder.count
    @exports_count = Export.count
    @recent_orders = Order.order(created_at: :desc).limit(10)
    @recent_production_orders = ProductionOrder.recent.limit(5)
  end
end
