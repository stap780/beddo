module MarketplaceCatalog
  Row = Struct.new(
    :external_key,
    :seller_article,
    :title,
    :price,
    :old_price,
    :vat,
    :barcode,
    :weight,
    :package_width,
    :package_height,
    :package_length,
    :image_urls,
    :payload,
    keyword_init: true
  ) do
    def variant_attributes
      {
        sku: seller_article,
        title: title,
        price: price,
        old_price: old_price,
        vat: vat,
        barcode: barcode,
        weight: weight,
        package_width: package_width,
        package_height: package_height,
        package_length: package_length
      }.compact
    end
  end
end
