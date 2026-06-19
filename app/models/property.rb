class Property < ApplicationRecord
  has_many :characteristics, -> { order(:title) }, dependent: :destroy
  has_many :features, dependent: :destroy
  accepts_nested_attributes_for :characteristics, allow_destroy: true, reject_if: :all_blank

  scope :ordered, -> { order(title: :asc) }

  validates :title, presence: true, uniqueness: true
  validates :handle, uniqueness: true, allow_nil: true

  before_validation :generate_handle_from_title, if: -> { handle.blank? || title_changed? }

  private

  def generate_handle_from_title
    base = title.to_s.downcase.gsub(/[^a-z0-9а-яё\s]/i, "").squish.tr(" ", "_")
    base = "property_#{SecureRandom.hex(4)}" if base.blank?

    candidate = base
    counter = 1
    while Property.where.not(id: id).exists?(handle: candidate)
      counter += 1
      candidate = "#{base}_#{counter}"
    end

    self.handle = candidate
  end
end
