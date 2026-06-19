require "net/http"
require "json"
require "uri"

module WbApi
  class Client
    BASE_URL = "https://marketplace-api.wildberries.ru"

    class Error < StandardError; end

    def initialize(wb)
      @wb = wb
    end

    def get(path, params: {})
      raise Error, "Не задан Token для #{@wb.name}" if @wb.token.blank?

      uri = URI("#{BASE_URL}#{path}")
      uri.query = URI.encode_www_form(params) if params.present?

      request = Net::HTTP::Get.new(uri)
      request["Authorization"] = @wb.token
      request["Accept"] = "application/json"

      response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, read_timeout: 60, open_timeout: 15) do |http|
        http.request(request)
      end

      parsed = JSON.parse(response.body)
      unless response.is_a?(Net::HTTPSuccess)
        message = parsed.is_a?(Hash) ? parsed["message"] || parsed.to_s : response.body
        raise Error, "WB API #{response.code}: #{message}"
      end

      parsed
    end
  end
end
