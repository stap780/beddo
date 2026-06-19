class CatalogImportReview < ApplicationRecord
  belongs_to :catalog_import, optional: true

  validates :source, :account_type, :account_id, :external_key, presence: true

  def account_name
    account_type.constantize.find_by(id: account_id)&.name || "#{account_type} ##{account_id}"
  end
end
