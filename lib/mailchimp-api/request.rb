# frozen_string_literal: true

require "json"

module MailchimpAPI
  class Request
    attr_reader \
      :init_http_method,
      :init_base_url,
      :init_path,
      :init_query,
      :init_body,
      :init_headers,
      :http_request

    # rubocop:disable Metrics/ParameterLists, Metrics/MethodLength
    def initialize(http_method, url:, path:, query: nil, body: nil, headers: nil)
      @init_http_method = http_method
      @init_url = url
      @init_path = path
      @init_query = query
      @init_body = body
      @init_headers = headers

      uri = prepare_uri(url, path, query)
      headers = prepare_headers(headers)
      body = prepare_body(body)
      http_method = prepare_http_method(http_method, headers)

      @http_request = build_http_request(http_method, uri: uri, body: body, headers: headers)
    end
    # rubocop:enable Metrics/ParameterLists, Metrics/MethodLength

    # @return [String] HTTP request method name
    def method
      http_request.method # "GET", "POST", "PUT", "PATCH", "DELETE"
    end

    # @return [String] HTTP request full path
    def path
      http_request.path
    end

    # @return [URI] HTTP request URI
    def uri
      http_request.uri
    end

    # @return [String, nil] HTTP request body
    def body
      http_request.body
    end

    # @return [Hash] HTTP request query params
    def query
      @query ||= uri.query ? URI.decode_www_form(uri.query).to_h.transform_keys!(&:to_sym) : {}
    end

    # @return [Hash] HTTP request headers
    def headers
      http_request.each_header.to_h
    end

    private

    def build_http_request(http_method, uri:, body:, headers:)
      http_request = http_method.new(uri, "accept-encoding" => nil, "content-type" => "application/json")

      headers.each { |key, value| http_request[key] = value }
      http_request.body = body

      http_request
    end

    def prepare_uri(url, path, query)
      URIBuilder.call(url: url, path: path, query: query)
    end

    def prepare_headers(headers)
      return {} unless headers

      headers.transform_keys { |key| key.to_s.downcase }
    end

    def prepare_body(body)
      JSON.dump(body) unless body.nil?
    end

    def prepare_http_method(default_http_method, headers)
      headers["x-http-method-override"] ? Net::HTTP::Post : default_http_method
    end
  end
end
