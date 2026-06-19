module MarketplaceCatalog
  class Importer
    Result = Struct.new(:created_count, :updated_count, :queued_count, keyword_init: true)

    def self.call(catalog_import:)
      new(catalog_import).call
    end

    def initialize(catalog_import)
      @catalog_import = catalog_import
    end

    def call
      raise "Файл не прикреплён" unless @catalog_import.file.attached?

      account = account_for_import
      upsert = Upsert.new(catalog_import: @catalog_import, account: account, source: @catalog_import.source)

      @catalog_import.file.open(tmpdir: Rails.root.join("tmp")) do |file|
        parser_for(file.path).each_row do |row|
          upsert.call(row)
        end
      end

      @catalog_import.update!(
        created_count: upsert.created_count,
        updated_count: upsert.updated_count,
        queued_count: upsert.queued_count
      )

      Result.new(
        created_count: upsert.created_count,
        updated_count: upsert.updated_count,
        queued_count: upsert.queued_count
      )
    end

    private

    def account_for_import
      case @catalog_import.source
      when "ozon"
        @catalog_import.ozon || raise("Не выбран аккаунт Ozon")
      when "wb"
        @catalog_import.wb || raise("Не выбран аккаунт WB")
      else
        raise "Неизвестный источник: #{@catalog_import.source}"
      end
    end

    def parser_for(file_path)
      case @catalog_import.source
      when "ozon"
        OzonParser.new(file_path: file_path)
      when "wb"
        WbParser.new(file_path: file_path)
      else
        raise "Неизвестный источник: #{@catalog_import.source}"
      end
    end
  end
end
