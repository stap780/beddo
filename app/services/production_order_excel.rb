require "caxlsx"

class ProductionOrderExcel
  def self.summary(production_order)
    package = Axlsx::Package.new
    sheet = package.workbook.add_worksheet(name: "Summary")
    sheet.add_row %w[Наименование Количество]
    production_order.production_order_items.order(:production_title).each do |item|
      sheet.add_row [item.production_title, item.quantity]
    end
    StringIO.new(package.to_stream.read)
  end

  def self.detail(orders)
    package = Axlsx::Package.new
    sheet = package.workbook.add_worksheet(name: "Detail")
    sheet.add_row ["Отгрузка", "Наименование", "Артикул MP", "Количество", "ID площадки"]
    orders.each do |order|
      order.order_items.each do |item|
        sheet.add_row [
          order.number.presence || order.external_id,
          item.variant&.product&.title || item.title,
          item.variant&.sku || item.sku,
          item.quantity,
          item.external_sku
        ]
      end
    end
    StringIO.new(package.to_stream.read)
  end
end
