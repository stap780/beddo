class Varbind < ApplicationRecord
  belongs_to :record, polymorphic: true
  belongs_to :bindable, polymorphic: true

  validates :value, presence: true
  validate :value_unique_per_integration
  validate :record_has_single_binding_per_integration
  validate :variant_has_single_binding

  def self.ransackable_attributes(_auth_object = nil)
    attribute_names
  end

  def self.integration_types
    %w[Ozon Wb Mvideo]
  end

  def marketplace_label
    return if bindable.blank?

    prefix = case bindable_type
             when "Ozon" then "Ozon"
             when "Wb" then "WB"
             else bindable_type
             end
    "#{prefix} — #{bindable.name}"
  end

  private

  def value_unique_per_integration
    return if value.blank? || bindable_id.blank? || bindable_type.blank?

    scope = Varbind.where(bindable_id: bindable_id, bindable_type: bindable_type, value: value)
    scope = scope.where.not(id: id) if persisted?
    return unless scope.exists?

    errors.add(:base, "ID #{value} уже привязан к другому #{record_entity_label(scope.first.record_type)}")
  end

  def record_has_single_binding_per_integration
    return if record_id.blank? || record_type.blank? || bindable_id.blank? || bindable_type.blank?

    scope = Varbind.where(
      record_type: record_type,
      record_id: record_id,
      bindable_id: bindable_id,
      bindable_type: bindable_type
    )
    scope = scope.where.not(id: id) if persisted?
    return unless scope.exists?

    errors.add(:base, "у #{record_entity_label(record_type)} может быть только одна привязка к данной интеграции")
  end

  def variant_has_single_binding
    return unless record_type == "Variant"
    return if record_id.blank?

    scope = Varbind.where(record_type: "Variant", record_id: record_id)
    scope = scope.where.not(id: id) if persisted?
    return unless scope.exists?

    errors.add(:base, "у варианта может быть только одна привязка к магазину")
  end

  def record_entity_label(type)
    type.to_s == "Product" ? "товару" : "варианту"
  end
end
