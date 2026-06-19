class Characteristic < ApplicationRecord
  belongs_to :property
  has_many :features, dependent: :destroy

  validates :title, presence: true, uniqueness: { scope: :property_id }

  scope :collection_for_select, ->(property_id, selected_id = nil, limit = 50) do
    rel = where(property_id: property_id)
    selected = selected_id.present? ? rel.where(id: selected_id) : none
    top = rel.order(title: :asc).limit(limit)

    (selected.to_a + top.to_a).uniq(&:id).map { |characteristic| [characteristic.title, characteristic.id] }
  end

  def self.ransackable_attributes(_auth_object = nil)
    attribute_names
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[property features]
  end
end
