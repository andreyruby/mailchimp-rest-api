# frozen_string_literal: true

require "json"

module MailchimpAPI
  # Request class for handling Mailchimp API requests
  # @api public
  class Request
    # @return [Net::HTTP::Request] The HTTP request object
    # @return [String] The initial HTTP method
    # @return [String] The initial base URL
    # @return [String] The initial path
    # @return [Hash] The initial query parameters
    # @return [Hash] The initial request body
    # @return [Hash] The initial request headers
    attr_reader \
      :init_http_method,
      :init_base_url,
      :init_path,
      :init_query,
      :init_body,
      :init_headers,
      :http_request

    # Initializes a new API request
    # @param http_method [Net::HTTP::Request] HTTP method class
    # @param url [String] Base URL for the request
    # @param path [String] API endpoint path
    # @param query [Hash] Optional query parameters
    # @param body [Hash] Optional request body
    # @param headers [Hash] Optional request headers. Setting "accept-encoding" turns off
    #   Net::HTTP's automatic gzip/deflate decompression of the response body
    # @example
    #   request = MailchimpAPI::Request.new(
    #     Net::HTTP::Get,
    #     url: "https://us1.api.mailchimp.com/3.0/",
    #     path: "/lists",
    #     query: { count: 10 }
    #   )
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

    # @return [String] HTTP request method name
    # @example
    #   request.method # => "GET"
    def method
      http_request.method # "GET", "POST", "PUT", "PATCH", "DELETE"
    end

    # @return [String] HTTP request full path
    # @example
    #   request.path # => "/lists?count=10"
    def path
      http_request.path
    end

    # @return [URI] HTTP request URI
    # @example
    #   request.uri # => #<URI::HTTPS https://us1.api.mailchimp.com/3.0/lists?count=10>
    def uri
      http_request.uri
    end

    # @return [String, nil] HTTP request body
    # @example
    #   request.body # => '{"name":"New List"}'
    def body
      http_request.body
    end

    # @return [Hash] HTTP request query params
    # @example
    #   request.query # => { count: 10 }
    def query
      @query ||= uri.query ? URI.decode_www_form(uri.query).to_h.transform_keys!(&:to_sym) : {}
    end

    # @return [Hash] HTTP request headers
    # @example
    #   request.headers # => { "content-type" => "application/json" }
    def headers
      http_request.each_header.to_h
    end

    private

    # @api private
    def build_http_request(http_method, uri:, body:, headers:)
      # No "accept-encoding" here: any accept-encoding key, even nil, turns off
      # Net::HTTP's default Accept-Encoding and its gzip/deflate decoding, and
      # Mailchimp sends gzip-compressed error bodies. A caller's own
      # accept-encoding header (applied below) turns decoding off as well.
      http_request = http_method.new(uri, "content-type" => "application/json")

      headers.each { |key, value| http_request[key] = value }
      http_request.body = body

      http_request
    end

    # @api private
    def prepare_uri(url, path, query)
      URIBuilder.call(url: url, path: path, query: query)
    end

    # @api private
    def prepare_headers(headers)
      return {} unless headers

      headers.transform_keys { |key| key.to_s.downcase }
    end

    # @api private
    def prepare_body(body)
      JSON.dump(body) unless body.nil?
    end

    # @api private
    def prepare_http_method(default_http_method, headers)
      headers["x-http-method-override"] ? Net::HTTP::Post : default_http_method
    end
  end
end
