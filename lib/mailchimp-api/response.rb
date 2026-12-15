# frozen_string_literal: true

require "json"
require "zlib"

module MailchimpAPI
  # Response class for handling Mailchimp API responses
  # @api public
  class Response
    # List of Net::HTTP responses that can be retried
    RETRYABLE_RESPONSES = [
      Net::HTTPServerError,    # 5xx
      Net::HTTPTooManyRequests # 429
    ].freeze

    # @return [Net::HTTP::Response] Original Net::HTTP::Response object
    attr_reader :http_response

    # @return [Request] Request object
    attr_reader :request

    # Initializes Response object
    # @param http_response [Net::HTTP::Response] original response
    # @param request [Request] Request that generates this response
    # @return [Response] Initialized Response object
    # @example
    #   response = MailchimpAPI::Response.new(http_response, request: request)
    def initialize(http_response, request:)
      @request = request
      @http_response = http_response
      @http_status = nil
      @http_headers = nil
      @http_body = nil
      @body = nil
    end

    # Parses JSON body if response body contains JSON or returns original
    # http body string
    # @return [Hash, String] Parsed response body (with symbolized keys)
    # @example
    #   response.body # => { id: "123", name: "Example List" }
    def body
      @body ||= json_response? ? parse_json(http_body) : http_body
    end

    # @return [Integer] HTTP status as Integer
    # @example
    #   response.http_status # => 200
    def http_status
      @http_status ||= http_response.code.to_i
    end

    # @return [Hash] HTTP headers as Hash. When the body was gzip-decompressed
    #   by {#http_body}, "content-encoding" is removed and "content-length"
    #   matches the decompressed body, as Net::HTTP does for bodies it decodes.
    # @example
    #   response.http_headers # => { "content-type" => "application/json" }
    def http_headers
      @http_headers ||= begin
        headers = http_response.each_header.to_h

        if gunzipped_http_body
          headers.delete("content-encoding")
          headers["content-length"] = gunzipped_http_body.bytesize.to_s if headers.key?("content-length")
        end

        headers
      end
    end

    # @return [String] Original http body, decompressed if it is still gzip-encoded
    # @example
    #   response.http_body # => '{"id":"123","name":"Example List"}'
    def http_body
      @http_body ||= gunzipped_http_body || http_response.body
    end

    # Takes specific key from body, returns nil if key not present in parsed body
    # @param key [String, Symbol] Key to fetch from response body
    # @return [Object, nil] Value for the given key or nil if not found
    # @example
    #   response[:id] # => "123"
    def [](key)
      body[key.to_sym] if body.is_a?(Hash)
    end

    # Fetches specific key from body, raises error if key not exists
    # @param key [String, Symbol] Key to fetch from response body
    # @return [Object] Value for the given key
    # @raise [KeyError] if key is not found in response body
    # @example
    #   response.fetch(:id) # => "123"
    def fetch(key)
      data = body.is_a?(Hash) ? body : {}
      data.fetch(key.to_sym)
    end

    # Checks http status code is 2xx
    # @return [Boolean] Returns true if response has success status code (2xx)
    # @example
    #   response.success? # => true
    def success?
      http_response.is_a?(Net::HTTPSuccess)
    end

    # Checks http status code is not 2xx
    # @return [Boolean] Returns true if response has not success status code
    # @example
    #   response.failed? # => false
    def failed?
      !success?
    end

    # Checks if response status code is retriable (5xx, 409, 429)
    # @api private
    # @return [Boolean] Returns true if status code is retriable (5xx, 409, 429)
    def retryable?
      failed? && RETRYABLE_RESPONSES.any? { |retryable_class| http_response.is_a?(retryable_class) }
    end

    # Instance representation string. Default was overwritten to hide secrets
    # @return [String] String representation of the response
    # @example
    #   response.inspect # => "#<MailchimpAPI::Response (200)>"
    def inspect
      "#<#{self.class.name} (#{http_response.code})>"
    end

    private

    # Net::HTTP decompresses gzip bodies itself unless the request has its own
    # accept-encoding header; Mailchimp gzips error bodies even when asked for
    # "identity". So a body still marked as gzip is decompressed here.
    # @api private
    def gunzipped_http_body
      return @gunzipped_http_body if defined?(@gunzipped_http_body)

      @gunzipped_http_body = gzip_encoded? ? gunzip(http_response.body) : nil
    end

    # @api private
    def gzip_encoded?
      encoding = http_response["content-encoding"]
      !encoding.nil? && %w[gzip x-gzip].include?(encoding.strip.downcase)
    end

    # @api private
    def gunzip(body)
      Zlib.gunzip(body) if body.is_a?(String) && !body.empty?
    rescue Zlib::Error
      nil
    end

    # @api private
    def json_response?
      content_type = http_response["content-type"]
      !content_type.nil? && content_type.include?("json")
    end

    # @api private
    def parse_json(json)
      JSON.parse(json, symbolize_names: true)
    rescue JSON::ParserError, TypeError
      json
    end
  end
end
