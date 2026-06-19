class Export < ApplicationRecord
  FORMATS = %w[csv xlsx].freeze
  STATUSES = %w[pending processing completed failed].freeze
  MARKETPLACES = %w[ozon wb mvideo].freeze

  belongs_to :user
  has_many :export_columns, -> { order(:id) }, dependent: :destroy, inverse_of: :export
  has_one_attached :template_file
  has_one_attached :export_file

  accepts_nested_attributes_for :export_columns, allow_destroy: true

  validates :name, presence: true
  validates :format, inclusion: { in: FORMATS }
  validates :status, inclusion: { in: STATUSES }
  validates :marketplace, inclusion: { in: MARKETPLACES }, allow_blank: true
  validate :template_file_presence, on: :create

  scope :recent, -> { order(created_at: :desc) }

  private

  def template_file_presence
    errors.add(:template_file, "нужно загрузить") unless template_file.attached?
  end
end
