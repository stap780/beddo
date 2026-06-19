module MarketplaceCatalog
  class Upsert
    def initialize(catalog_import:, account:, source:)
      @catalog_import = catalog_import
      @account = account
      @source = source
      @created_count = 0
      @updated_count = 0
      @queued_count = 0
    end

    attr_reader :created_count, :updated_count, :queued_count

    def call(row)
      product = ArticleMapping.product_for(row.seller_article)
      if product
        upsert_variant!(product, row)
      else
        queue_review!(row)
      end
    end

    def attach_row_to_product!(product, row)
      upsert_variant!(product, row)
    end

    private

    def upsert_variant!(product, row)
      binding = Varbind.find_by(bindable: @account, value: row.external_key)
      if binding
        variant = binding.record
        variant.update!(row.variant_attributes)
        @updated_count += 1
      else
        variant = product.variants.create!(row.variant_attributes)
        variant.bindings.create!(bindable: @account, value: row.external_key)
        @created_count += 1
      end

      import_images!(variant, row.image_urls) if row.image_urls.present?
    end

    def import_images!(variant, urls)
      ImageImporter.call(variant: variant, urls: urls)
    end

    def queue_review!(row)
      review = CatalogImportReview.find_or_initialize_by(
        account_type: @account.class.name,
        account_id: @account.id,
        external_key: row.external_key
      )
      review.assign_attributes(
        catalog_import: @catalog_import,
        source: @source,
        seller_sku: row.seller_article,
        title: row.title,
        payload: row.payload
      )
      review.save!
      @queued_count += 1 if review.previously_new_record?
    end
  end
end
