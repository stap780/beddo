module MarketplaceCatalog
  module ImageUrls
    PHOTO_HEADERS = [
      "Ссылки на фото",
      "Ссылки на фото*",
      "Главное фото",
      "Дополнительные фото",
      "Фото",
      "Фото (URL)"
    ].freeze

    DEVELOPMENT_LIMIT = 2

    module_function

    def from_row(values, headers)
      raw = PHOTO_HEADERS.filter_map { |title| cell(values, headers, title) }.join(";")
      urls = ImageUrlParser.parse(raw)
      if urls.empty?
        headers.each do |title, index|
          next unless title.match?(/фото/i)

          urls.concat(ImageUrlParser.parse(values[index]))
        end
        urls.uniq!
      end

      limit_for_environment(urls)
    end

    def limit_for_environment(urls)
      return urls unless Rails.env.development?

      urls.first(DEVELOPMENT_LIMIT)
    end

    def cell(values, headers, title)
      index = headers[title]
      return if index.nil?

      values[index].presence
    end
  end
end
