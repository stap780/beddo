class WbsController < ApplicationController
  before_action :set_wb, only: %i[show edit update destroy]

  def index
    @wbs = Wb.order(:name)
  end

  def show
  end

  def new
    @wb = Wb.new
  end

  def create
    @wb = Wb.new(wb_params)

    respond_to do |format|
      if @wb.save
        @wbs = Wb.order(:name)
        flash.now[:notice] = "WB подключение создано"
        format.html { redirect_to wbs_path, notice: "WB подключение создано" }
        format.turbo_stream do
          render turbo_stream: turbo_close_offcanvas_flash + [
            turbo_stream.update(:wbs_actions, partial: "wbs/actions"),
            turbo_stream.update(:wbs, partial: "wbs/list", locals: { wbs: @wbs })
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
      if @wb.update(wb_params)
        flash.now[:notice] = "WB подключение обновлено"
        format.html { redirect_to wbs_path, notice: "WB подключение обновлено" }
        format.turbo_stream do
          render turbo_stream: turbo_close_offcanvas_flash + [
            turbo_stream.replace(@wb, partial: "wbs/wb", locals: { wb: @wb })
          ]
        end
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.turbo_stream { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @wb.destroy
    @wbs = Wb.order(:name)

    respond_to do |format|
      flash.now[:notice] = "WB подключение удалено"
      format.html { redirect_to wbs_path, notice: "WB подключение удалено" }
      format.turbo_stream do
        render turbo_stream: [
          render_turbo_flash,
          turbo_stream.update(:wbs_actions, partial: "wbs/actions"),
          turbo_stream.update(:wbs, partial: "wbs/list", locals: { wbs: @wbs })
        ]
      end
    end
  end

  private

  def set_wb
    @wb = Wb.find(params[:id])
  end

  def wb_params
    params.require(:wb).permit(:name, :token, settings: {})
  end
end
