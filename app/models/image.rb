class Image < ApplicationRecord
  belongs_to :variant

  has_one_attached :file do |attachable|
    attachable.variant :thumb, resize_to_limit: [400, 400]
  end

  validates :position, numericality: { only_integer: true, greater_than: 0 }
  validate :file_or_url_present
  validate :single_main_per_variant

  before_validation :set_position_if_nil, on: :create
  before_validation :unset_other_mains, if: :main?

  def public_url
    return url if url.present?
    return unless file.attached?

    service = file.service
    if service.respond_to?(:bucket) && service.bucket.respond_to?(:name)
      "https://s3.timeweb.cloud/#{service.bucket.name}/#{file.blob.key}"
    else
      Rails.application.routes.url_helpers.rails_blob_path(file, only_path: true)
    end
  end

  private

  def file_or_url_present
    return if file.attached? || url.present?

    errors.add(:base, "нужен файл или URL")
  end

  def single_main_per_variant
    return unless main?

    scope = Image.where(variant_id: variant_id, main: true)
    scope = scope.where.not(id: id) if persisted?
    errors.add(:main, "у варианта может быть только одно главное фото") if scope.exists?
  end

  def set_position_if_nil
    return if position.present?

    last = variant.images.maximum(:position).to_i
    self.position = last + 1
  end

  def unset_other_mains
    return if variant_id.blank?

    scope = variant.images.where(main: true)
    scope = scope.where.not(id: id) if persisted?
    scope.update_all(main: false)
  end
end
