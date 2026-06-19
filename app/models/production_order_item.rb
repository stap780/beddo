class ProductionOrderItem < ApplicationRecord
  belongs_to :production_order
  belongs_to :product, optional: true
  belongs_to :variant, optional: true

  validates :production_title, presence: true
  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
end
