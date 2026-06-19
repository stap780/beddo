class MvideosController < ApplicationController
  before_action :set_mvideo, only: %i[show edit update destroy]

  def index
    @mvideos = Mvideo.order(:name)
  end

  def show
  end

  def new
    @mvideo = Mvideo.new
  end

  def create
    @mvideo = Mvideo.new(mvideo_params)

    respond_to do |format|
      if @mvideo.save
        @mvideos = Mvideo.order(:name)
        flash.now[:notice] = "MVideo подключение создано"
        format.html { redirect_to mvideos_path, notice: "MVideo подключение создано" }
        format.turbo_stream do
          render turbo_stream: turbo_close_offcanvas_flash + [
            turbo_stream.update(:mvideos_actions, partial: "mvideos/actions"),
            turbo_stream.update(:mvideos, partial: "mvideos/list", locals: { mvideos: @mvideos })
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
      if @mvideo.update(mvideo_params)
        flash.now[:notice] = "MVideo подключение обновлено"
        format.html { redirect_to mvideos_path, notice: "MVideo подключение обновлено" }
        format.turbo_stream do
          render turbo_stream: turbo_close_offcanvas_flash + [
            turbo_stream.replace(@mvideo, partial: "mvideos/mvideo", locals: { mvideo: @mvideo })
          ]
        end
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.turbo_stream { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @mvideo.destroy
    @mvideos = Mvideo.order(:name)

    respond_to do |format|
      flash.now[:notice] = "MVideo подключение удалено"
      format.html { redirect_to mvideos_path, notice: "MVideo подключение удалено" }
      format.turbo_stream do
        render turbo_stream: [
          render_turbo_flash,
          turbo_stream.update(:mvideos_actions, partial: "mvideos/actions"),
          turbo_stream.update(:mvideos, partial: "mvideos/list", locals: { mvideos: @mvideos })
        ]
      end
    end
  end

  private

  def set_mvideo
    @mvideo = Mvideo.find(params[:id])
  end

  def mvideo_params
    params.require(:mvideo).permit(:name, :token, :seller_id, settings: {})
  end
end
