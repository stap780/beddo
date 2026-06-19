class EmailDeliveriesController < ApplicationController
  def index
    @email_deliveries = EmailDelivery.recent.paginate(page: params[:page], per_page: 25)
  end

  def show
    @email_delivery = EmailDelivery.find(params[:id])
  end
end
