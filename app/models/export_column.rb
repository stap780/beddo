class ExportColumn < ApplicationRecord
  belongs_to :export, inverse_of: :export_columns

  validates :header_title, presence: true
end
