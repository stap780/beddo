class ExportService
  def initialize(export)
    @export = export
  end

  def call
    @export.update!(status: "processing")
    # TODO: template-based XLSX fill for Ozon/WB
    @export.update!(status: "completed", exported_at: Time.current)
    true
  rescue StandardError => e
    @export.update!(status: "failed", error_message: e.message)
    false
  end
end
