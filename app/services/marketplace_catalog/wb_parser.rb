module MarketplaceCatalog
  class WbParser
    SHEET_NAME = "Товары"
    HEADER_ROW = 3
    DATA_START_ROW = 5

    def initialize(file_path:)
      @file_path = file_path
    end

    def each_row
      workbook = Roo::Spreadsheet.open(@file_path, extension: :xlsx)
      sheet = workbook.sheet(SHEET_NAME)
      headers = index_headers(sheet.row(HEADER_ROW))

      (DATA_START_ROW..sheet.last_row).each do |row_number|
        values = sheet.row(row_number)
        seller_article = cell(values, headers, "Артикул продавца")
        nm_id = cell(values, headers, "Артикул WB")
        next if seller_article.blank? || nm_id.blank?

        yield Row.new(
          external_key: nm_id.to_s.strip,
          seller_article: seller_article.to_s.strip,
          title: cell(values, headers, "Наименование"),
          price: decimal(cell(values, headers, "Цена")),
          barcode: cell(values, headers, "Баркоды"),
          weight: weight_grams(cell(values, headers, "Вес с упаковкой (кг)")),
          package_width: integer(cell(values, headers, "Ширина упаковки")),
          package_height: integer(cell(values, headers, "Высота упаковки")),
          package_length: integer(cell(values, headers, "Длина упаковки")),
          image_urls: ImageUrls.from_row(values, headers),
          payload: row_payload(values, headers)
        )
      end
    end

    private

    def index_headers(header_row)
      header_row.each_with_index.with_object({}) do |(title, index), map|
        key = title.to_s.squish
        map[key] = index if key.present?
      end
    end

    def cell(values, headers, title)
      index = headers[title]
      return if index.nil?

      values[index].presence
    end

    def row_payload(values, headers)
      headers.transform_values { |index| values[index] }.compact
    end

    def decimal(value)
      return if value.blank?

      BigDecimal(value.to_s.gsub(",", "."))
    rescue ArgumentError
      nil
    end

    def integer(value)
      return if value.blank?

      value.to_i
    end

    def weight_grams(value)
      return if value.blank?

      (BigDecimal(value.to_s.gsub(",", ".")) * 1000).to_i
    rescue ArgumentError
      nil
    end
  end
end
