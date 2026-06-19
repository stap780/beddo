class ExportsController < ApplicationController
  before_action :set_export, only: %i[show edit update destroy run]

  def index
    @exports = Export.recent.includes(:user).paginate(page: params[:page], per_page: 25)
  end

  def show
  end

  def new
    @export = Current.user.exports.build(format: "xlsx", status: "pending")
  end

  def create
    @export = Current.user.exports.build(export_params)
    if @export.save
      ExportTemplateColumnsImporter.call(@export)
      redirect_to @export, notice: "Шаблон загружен"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @export.update(export_params)
      redirect_to @export, notice: "Сопоставление сохранено"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @export.destroy
    redirect_to exports_path, notice: "Экспорт удалён"
  end

  def run
    ExportJob.perform_later(@export.id)
    redirect_to @export, notice: "Экспорт поставлен в очередь"
  end

  private

  def set_export
    @export = Export.find(params[:id])
  end

  def export_params
    params.require(:export).permit(
      :name, :format, :marketplace, :template_file,
      export_columns_attributes: [:id, :field_key, :header_title, :sheet_name, :_destroy]
    )
  end
end
