class ProductionOrder < ApplicationRecord
  STATUSES = %w[pending processing completed failed].freeze

  belongs_to :user, optional: true
  has_many :orders, dependent: :nullify
  has_many :production_order_items, dependent: :destroy
  has_one_attached :summary_file
  has_one_attached :detail_file

  validates :status, inclusion: { in: STATUSES }

  scope :recent, -> { order(created_at: :desc) }

  def completed?
    status == "completed"
  end
end
