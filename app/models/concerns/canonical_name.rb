module CanonicalName
  extend ActiveSupport::Concern

  class_methods do
    def normalize_canonical_key(value)
      return if value.blank?

      key = value.to_s.strip.downcase
      key = key.tr("х×", "xx")
      key.gsub(/\s+/, " ")
    end
  end
end
