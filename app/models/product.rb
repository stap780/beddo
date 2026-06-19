class Product < ApplicationRecord
  include CanonicalName

  STATUSES = %w[draft active archived].freeze

  has_many :variants, -> { order(:id) }, dependent: :destroy
  has_many :article_mappings, dependent: :destroy
  has_many :production_order_items, dependent: :nullify
  accepts_nested_attributes_for :variants, allow_destroy: true

  validates :title, presence: true
  validates :canonical_key, presence: true, uniqueness: true
  validates :status, inclusion: { in: STATUSES }

  before_validation :assign_canonical_key

  def self.ransackable_attributes(_auth_object = nil)
    attribute_names
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[variants article_mappings]
  end

  def self.ransackable_scopes(_auth_object = nil)
    [:catalog_account]
  end

  scope :catalog_account, lambda { |value|
    case value.to_s
    when "", nil
      all
    when "none"
      where.not(id: joins(variants: :bindings).distinct.select(:id))
    when "any"
      joins(variants: :bindings).distinct
    else
      type, id = value.split(":", 2)
      next all if type.blank? || id.blank?

      joins(variants: :bindings).where(varbinds: { bindable_type: type, bindable_id: id }).distinct
    end
  }

  def first_variant
    variants.first
  end

  def marketplace_account_names
    variants.flat_map(&:bindings).filter_map(&:marketplace_label).uniq.sort
  end

  private

  def assign_canonical_key
    self.canonical_key = self.class.normalize_canonical_key(canonical_key.presence || title)
  end
end
