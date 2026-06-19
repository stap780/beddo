class Variant < ApplicationRecord
  include Bindable

  belongs_to :product
  has_many :features, -> { order(:property_id) }, as: :featureable, dependent: :destroy
  has_many :images, -> { order(:position, :id) }, dependent: :destroy
  has_many :order_items, dependent: :nullify
  has_many :production_order_items, dependent: :nullify
  accepts_nested_attributes_for :images, allow_destroy: true, reject_if: :all_blank
  accepts_nested_attributes_for :features, allow_destroy: true,
    reject_if: proc { |attrs| attrs["property_id"].blank? && attrs["characteristic_id"].blank? }

  validates :price, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :old_price, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :vat, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  def self.ransackable_attributes(_auth_object = nil)
    attribute_names
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[product images bindings]
  end

  def display_title
    title.presence || product.title
  end

  def main_image
    images.find_by(main: true) || images.order(:position, :id).first
  end

  def additional_images
    scope = images.order(:position, :id)
    main = main_image
    main ? scope.where.not(id: main.id) : scope
  end
end
