class CatalogImportsController < ApplicationController
  before_action :set_catalog_import, only: :show

  def index
    @catalog_imports = CatalogImport.includes(:ozon, :wb, :user).order(created_at: :desc).paginate(page: params[:page], per_page: 25)
  end

  def new
    @catalog_import = CatalogImport.new(source: params[:source].presence || "ozon")
  end

  def create
    @catalog_import = CatalogImport.new(catalog_import_params)
    @catalog_import.user = Current.user

    if @catalog_import.save
      CatalogImportJob.perform_later(@catalog_import.id)
      redirect_to catalog_imports_path, notice: "Импорт каталога поставлен в очередь"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
  end

  private

  def set_catalog_import
    @catalog_import = CatalogImport.find(params[:id])
  end

  def catalog_import_params
    params.require(:catalog_import).permit(:source, :ozon_id, :wb_id, :file)
  end
end
