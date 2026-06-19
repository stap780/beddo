class EmailDelivery < ApplicationRecord
  belongs_to :recipient, polymorphic: true
  belongs_to :record, polymorphic: true, optional: true
  has_one_attached :attachment

  STATUSES = %w[pending sent failed].freeze

  validates :status, inclusion: { in: STATUSES }
  validates :mailer_class, :mailer_method, :recipient_email, presence: true

  scope :recent, -> { order(created_at: :desc) }
end
