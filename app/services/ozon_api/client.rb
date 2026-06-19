require "net/http"
require "json"

module OzonApi
  class Client
    BASE_URL = "https://api-seller.ozon.ru"

    class Error < StandardError; end

    def initialize(ozon)
      @ozon = ozon
    end

    def post(path, body)
      raise Error, "Не задан Client-Id для #{@ozon.name}" if @ozon.client_id.blank?
      raise Error, "Не задан Api-Key для #{@ozon.name}" if @ozon.api_key.blank?

      uri = URI("#{BASE_URL}#{path}")
      request = Net::HTTP::Post.new(uri)
      request["Client-Id"] = @ozon.client_id
      request["Api-Key"] = @ozon.api_key
      request["Content-Type"] = "application/json"
      request.body = JSON.generate(body)

      response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, read_timeout: 60, open_timeout: 15) do |http|
        http.request(request)
      end

      parsed = JSON.parse(response.body)
      unless response.is_a?(Net::HTTPSuccess)
        message = parsed.is_a?(Hash) ? parsed["message"] || parsed.to_s : response.body
        raise Error, "Ozon API #{response.code}: #{message}"
      end

      parsed
    end
  end
end
