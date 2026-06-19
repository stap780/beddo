class AllowBlankExportColumnFieldKey < ActiveRecord::Migration[8.1]
  def change
    change_column_null :export_columns, :field_key, true
  end
end
