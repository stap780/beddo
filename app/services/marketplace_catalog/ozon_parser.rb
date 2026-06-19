module MarketplaceCatalog
  class OzonParser
    SHEET_NAME = "Шаблон"
    HEADER_ROW = 2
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
        offer_id = cell(values, headers, "Артикул*")
        next if offer_id.blank? || offer_id.to_s.length > 80

        yield Row.new(
          external_key: offer_id.to_s.strip,
          seller_article: offer_id.to_s.strip,
          title: cell(values, headers, "Название товара"),
          price: decimal(cell(values, headers, "Цена, руб.*")),
          old_price: decimal(cell(values, headers, "Цена до скидки, руб.")),
          vat: integer(cell(values, headers, "НДС, %*")),
          barcode: cell(values, headers, "Штрихкод (Серийный номер / EAN)"),
          weight: integer(cell(values, headers, "Вес в упаковке, г*")),
          package_width: integer(cell(values, headers, "Ширина упаковки, мм*")),
          package_height: integer(cell(values, headers, "Высота упаковки, мм*")),
          package_length: integer(cell(values, headers, "Длина упаковки, мм*")),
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
  end
end
