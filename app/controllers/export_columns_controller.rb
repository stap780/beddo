class ExportColumnsController < ApplicationController
  before_action :set_export
  before_action :set_export_column, only: %i[edit update destroy]

  def new
    @export_column = @export.export_columns.build
  end

  def create
    @export_column = @export.export_columns.build(export_column_params)
    if @export_column.save
      redirect_to @export, notice: "Колонка добавлена"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @export_column.update(export_column_params)
      redirect_to @export, notice: "Колонка обновлена"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @export_column.destroy
    redirect_to @export, notice: "Колонка удалена"
  end

  private

  def set_export
    @export = Export.find(params[:export_id])
  end

  def set_export_column
    @export_column = @export.export_columns.find(params[:id])
  end

  def export_column_params
    params.require(:export_column).permit(:field_key, :header_title, :sheet_name)
  end
end
