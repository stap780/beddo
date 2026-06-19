class CatalogImport < ApplicationRecord
  SOURCES = %w[ozon wb].freeze

  belongs_to :ozon, optional: true
  belongs_to :wb, optional: true
  belongs_to :user, optional: true
  has_many :catalog_import_reviews, dependent: :nullify
  has_one_attached :file

  validates :source, presence: true, inclusion: { in: SOURCES }
  validate :account_presence
  validate :file_presence, on: :create

  before_validation :capture_filename, on: :create

  def account_label
    ozon&.name || wb&.name
  end

  private

  def account_presence
    case source
    when "ozon"
      errors.add(:ozon, "нужно выбрать аккаунт") if ozon.blank?
    when "wb"
      errors.add(:wb, "нужно выбрать аккаунт") if wb.blank?
    end
  end

  def file_presence
    errors.add(:file, "нужно прикрепить файл") unless file.attached?
  end

  def capture_filename
    self.filename = file.filename.to_s if file.attached? && filename.blank?
  end
end
