module MarketplaceCatalog
  class ImageImporter
    def self.call(variant:, urls:)
      new(variant: variant, urls: urls).call
    end

    def initialize(variant:, urls:)
      @variant = variant
      @urls = Array(urls).map(&:strip).reject(&:blank?)
    end

    def call
      return 0 if @urls.empty?

      @variant.images.where.not(url: [nil, ""]).destroy_all

      @urls.each_with_index do |url, index|
        @variant.images.create!(
          url: url,
          main: index.zero?,
          position: index + 1
        )
      end

      @urls.size
    rescue StandardError => e
      Rails.logger.warn("MarketplaceCatalog::ImageImporter: #{e.message}")
      0
    end
  end
end
