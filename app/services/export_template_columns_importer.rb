class ExportTemplateColumnsImporter
  HEADER_ROW = 2
  DATA_START_ROW = 5
  SERVICE_SHEETS = %w[configs info validation].freeze

  def self.call(export)
    new(export).call
  end

  def initialize(export)
    @export = export
  end

  def call
    return unless @export.template_file.attached?

    @export.export_columns.destroy_all
    @export.update_columns(header_row: HEADER_ROW, data_start_row: DATA_START_ROW)

    @export.template_file.open(tmpdir: Rails.root.join("tmp")) do |file|
      workbook = Roo::Spreadsheet.open(file.path, extension: :xlsx)
      workbook.sheets.each do |sheet_name|
        next if SERVICE_SHEETS.include?(sheet_name.to_s.downcase)

        sheet = workbook.sheet(sheet_name)
        next if sheet.last_row.blank? || sheet.last_row < HEADER_ROW

        headers = Array(sheet.row(HEADER_ROW))
        headers.each do |header|
          title = header.to_s.squish
          next if title.blank?

          @export.export_columns.create!(
            sheet_name: sheet_name,
            header_title: title,
            field_key: default_field_key_for(title)
          )
        end
      end
    end
  end

  private

  def default_field_key_for(header_title)
    normalized = header_title.downcase

    case normalized
    when /артикул/
      "variant.sku"
    when /название товара|наименование/
      "variant.title"
    when /цена, руб|цена$/
      "variant.price"
    when /цена до скидки/
      "variant.old_price"
    when /ндс/
      "variant.vat"
    when /штрихкод/
      "variant.barcode"
    when /вес/
      "variant.weight"
    when /ширина упаковки/
      "variant.package_width"
    when /высота упаковки/
      "variant.package_height"
    when /длина упаковки/
      "variant.package_length"
    when /главное фото/
      "variant.main_image"
    when /дополнительные фото/
      "variant.additional_images"
    else
      ""
    end
  end
end
