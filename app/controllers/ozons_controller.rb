class OzonsController < ApplicationController
  before_action :set_ozon, only: %i[show edit update destroy]

  def index
    @ozons = Ozon.order(:name)
  end

  def show
  end

  def new
    @ozon = Ozon.new
  end

  def create
    @ozon = Ozon.new(ozon_params)

    respond_to do |format|
      if @ozon.save
        @ozons = Ozon.order(:name)
        flash.now[:notice] = "Ozon подключение создано"
        format.html { redirect_to ozons_path, notice: "Ozon подключение создано" }
        format.turbo_stream do
          render turbo_stream: turbo_close_offcanvas_flash + [
            turbo_stream.update(:ozons_actions, partial: "ozons/actions"),
            turbo_stream.update(:ozons, partial: "ozons/list", locals: { ozons: @ozons })
          ]
        end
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
      if @ozon.update(ozon_params)
        flash.now[:notice] = "Ozon подключение обновлено"
        format.html { redirect_to ozons_path, notice: "Ozon подключение обновлено" }
        format.turbo_stream do
          render turbo_stream: turbo_close_offcanvas_flash + [
            turbo_stream.replace(@ozon, partial: "ozons/ozon", locals: { ozon: @ozon })
          ]
        end
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.turbo_stream { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @ozon.destroy
    @ozons = Ozon.order(:name)

    respond_to do |format|
      flash.now[:notice] = "Ozon подключение удалено"
      format.html { redirect_to ozons_path, notice: "Ozon подключение удалено" }
      format.turbo_stream do
        render turbo_stream: [
          render_turbo_flash,
          turbo_stream.update(:ozons_actions, partial: "ozons/actions"),
          turbo_stream.update(:ozons, partial: "ozons/list", locals: { ozons: @ozons })
        ]
      end
    end
  end

  private

  def set_ozon
    @ozon = Ozon.find(params[:id])
  end

  def ozon_params
    params.require(:ozon).permit(:name, :client_id, :api_key, settings: {})
  end
end
