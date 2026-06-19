class VariantCopier
  COPY_ATTRS = %w[
    sku title price old_price vat barcode weight
    package_width package_height package_length
  ].freeze

  def self.call(variant:)
    new(variant).call
  end

  def initialize(variant)
    @variant = variant
  end

  def call
    copy = @variant.product.variants.create!(@variant.attributes.slice(*COPY_ATTRS))

    @variant.features.find_each do |feature|
      copy.features.create!(
        property_id: feature.property_id,
        characteristic_id: feature.characteristic_id
      )
    end

    @variant.images.order(:position, :id).each do |image|
      next unless image.file.attached? || image.url.present?

      new_image = copy.images.new(
        url: image.url,
        main: image.main,
        position: image.position
      )
      new_image.file.attach(image.file.blob) if image.file.attached?
      new_image.save!
    end

    copy
  end
end
