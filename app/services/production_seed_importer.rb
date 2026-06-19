require "csv"

class ProductionSeedImporter
  SEED_DIR = Rails.root.join("db/seed_data")

  Result = Struct.new(:products_created, :products_updated, :mappings_created, :mappings_updated, :mappings_skipped, keyword_init: true)

  def self.call(**options)
    new(**options).call
  end

  def initialize(products_path: SEED_DIR.join("production_products.csv"), mappings_path: SEED_DIR.join("article_mappings.csv"))
    @products_path = products_path
    @mappings_path = mappings_path
  end

  def call
    result = Result.new(
      products_created: 0,
      products_updated: 0,
      mappings_created: 0,
      mappings_updated: 0,
      mappings_skipped: 0
    )

    Product.transaction do
      import_products!(result)
      import_mappings!(result)
    end

    result
  end

  private

  def import_products!(result)
    each_csv_row(@products_path) do |row|
      title = row["title"].to_s.strip
      canonical_key = Product.normalize_canonical_key(row["canonical_key"].presence || title)
      next if canonical_key.blank?

      product = Product.find_or_initialize_by(canonical_key: canonical_key)
      product.title = title
      product.status = "active" if product.new_record? || product.status == "draft"

      if product.new_record?
        product.save!
        result.products_created += 1
      elsif product.changed?
        product.save!
        result.products_updated += 1
      end
    end
  end

  def import_mappings!(result)
    each_csv_row(@mappings_path) do |row|
      seller_article = row["seller_article"].to_s.strip.gsub(/\A\u00a0/, "")
      next if seller_article.blank?

      canonical_key = Product.normalize_canonical_key(row["product_canonical_key"])
      product = Product.find_by(canonical_key: canonical_key)
      unless product
        result.mappings_skipped += 1
        next
      end

      mapping = ArticleMapping.find_or_initialize_by(seller_article: seller_article)
      mapping.product = product
      mapping.wb_article = row["wb_article"].to_s.strip.presence

      if mapping.new_record?
        mapping.save!
        result.mappings_created += 1
      elsif mapping.changed?
        mapping.save!
        result.mappings_updated += 1
      end
    end
  end

  def each_csv_row(path)
    raise "Seed file not found: #{path}" unless File.exist?(path)

    CSV.foreach(path, headers: true, encoding: "UTF-8") do |row|
      yield row
    end
  end
end
