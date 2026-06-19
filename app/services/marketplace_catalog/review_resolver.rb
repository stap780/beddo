module MarketplaceCatalog
  class ReviewResolver
    def self.attach!(review:, product:)
      new(review).attach!(product)
    end

    def self.create_product!(review:, title: nil)
      new(review).create_product!(title: title)
    end

    def initialize(review)
      @review = review
    end

    def attach!(product)
      resolve!(product: product)
    end

    def create_product!(title: nil)
      product = Product.create!(
        title: title.presence || @review.title.presence || @review.seller_sku,
        status: "active"
      )
      resolve!(product: product)
      product
    end

    private

    def resolve!(product:)
      account = account_for_review
      row = Row.new(
        external_key: @review.external_key,
        seller_article: @review.seller_sku,
        title: @review.title,
        payload: @review.payload
      )

      upsert = Upsert.new(catalog_import: @review.catalog_import, account: account, source: @review.source)
      upsert.attach_row_to_product!(product, row)
      @review.destroy!
    end

    def account_for_review
      @review.account_type.constantize.find(@review.account_id)
    end
  end
end
