class Order < ApplicationRecord
  SOURCES = %w[ozon wb mvideo manual].freeze
  STATUSES = %w[new sent_to_production].freeze

  belongs_to :ozon, optional: true
  belongs_to :wb, optional: true
  belongs_to :mvideo, optional: true
  belongs_to :production_order, optional: true
  has_many :order_items, dependent: :destroy

  validates :source, presence: true, inclusion: { in: SOURCES }
  validates :external_id, presence: true, uniqueness: { scope: :source }
  validates :status, inclusion: { in: STATUSES }

  scope :new_orders, -> { where(status: "new") }
  scope :available_for_production, -> { new_orders.where(production_order_id: nil) }

  def self.ransackable_attributes(_auth_object = nil)
    attribute_names
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[order_items ozon wb mvideo production_order]
  end

  def line_total
    order_items.sum { |item| item.quantity * item.price.to_f }
  end
end
