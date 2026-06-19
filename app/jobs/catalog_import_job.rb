class CatalogImportJob < ApplicationJob
  queue_as :default

  def perform(catalog_import_id)
    catalog_import = CatalogImport.find(catalog_import_id)
    MarketplaceCatalog::Importer.call(catalog_import: catalog_import)
  end
end
