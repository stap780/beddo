module MarketplaceCatalog
  class ImageUrlParser
    URL_PATTERN = %r{\Ahttps?://}i

    def self.parse(value)
      return [] if value.blank?

      value.to_s.split(/[;\n|,]+/).filter_map do |part|
        url = part.strip
        url if url.match?(URL_PATTERN)
      end.uniq
    end
  end
end
