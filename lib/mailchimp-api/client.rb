# frozen_string_literal: true

module MailchimpAPI
  # Client class for interacting with the Mailchimp REST API
  # @api public
  class Client
    # Current API version
    API_VERSION = MailchimpAPI::API_VERSION

    include APIMethods
    include BatchMethods

    # Initializes a new Mailchimp API client
    # @param api_key [String] Mailchimp API key in format <token>-<dc>
    # @param http_opts [Hash] Optional HTTP client configuration
    # @param retries [Integer] Number of retries for failed requests
    # @raise [ArgumentError] if api_key is invalid
    # @example
    #   client = MailchimpAPI::Client.new(api_key: "your-api-key-here")
    def initialize(api_key:, http_opts: nil, retries: nil)
      raise ArgumentError, "Invalid api_key" unless /\w+-\w+/.match?(api_key) # <token>-<dc>
      dc = api_key.split("-", 2).last # initial api_key must have format

      @api_key = api_key
      @api_url = "https://#{dc}.api.mailchimp.com/#{API_VERSION}/"
      @authorization_token = "Bearer #{api_key}"
      @config = Config.new(http_opts: http_opts, retries: retries)
    end

    # Sends a POST request to the Mailchimp API
    # @param path [String] API endpoint path
    # @param query [Hash] Optional query parameters
    # @param body [Hash] Optional request body
    # @param headers [Hash] Optional request headers. Setting "accept-encoding" turns off
    #   Net::HTTP's automatic gzip/deflate decompression of the response body
    # @return [Response] API response
    # @example
    #   client.post("/lists", body: { name: "New List" })
    def post(path, query: nil, body: nil, headers: nil)
      execute(Net::HTTP::Post, path, query: query, body: body, headers: headers)
    end

    # Sends a GET request to the Mailchimp API
    # @param path [String] API endpoint path
    # @param query [Hash] Optional query parameters
    # @param body [Hash] Optional request body
    # @param headers [Hash] Optional request headers. Setting "accept-encoding" turns off
    #   Net::HTTP's automatic gzip/deflate decompression of the response body
    # @return [Response] API response
    # @example
    #   client.get("/lists")
    def get(path, query: nil, body: nil, headers: nil)
      execute(Net::HTTP::Get, path, query: query, body: body, headers: headers)
    end

    # Sends a PATCH request to the Mailchimp API
    # @param path [String] API endpoint path
    # @param query [Hash] Optional query parameters
    # @param body [Hash] Optional request body
    # @param headers [Hash] Optional request headers. Setting "accept-encoding" turns off
    #   Net::HTTP's automatic gzip/deflate decompression of the response body
    # @return [Response] API response
    # @example
    #   client.patch("/lists/123", body: { name: "Updated List" })
    def patch(path, query: nil, body: nil, headers: nil)
      execute(Net::HTTP::Patch, path, query: query, body: body, headers: headers)
    end

    # Sends a PUT request to the Mailchimp API
    # @param path [String] API endpoint path
    # @param query [Hash] Optional query parameters
    # @param body [Hash] Optional request body
    # @param headers [Hash] Optional request headers. Setting "accept-encoding" turns off
    #   Net::HTTP's automatic gzip/deflate decompression of the response body
    # @return [Response] API response
    # @example
    #   client.put("/lists/123", body: { name: "Updated List" })
    def put(path, query: nil, body: nil, headers: nil)
      execute(Net::HTTP::Put, path, query: query, body: body, headers: headers)
    end

    # Sends a DELETE request to the Mailchimp API
    # @param path [String] API endpoint path
    # @param query [Hash] Optional query parameters
    # @param body [Hash] Optional request body
    # @param headers [Hash] Optional request headers. Setting "accept-encoding" turns off
    #   Net::HTTP's automatic gzip/deflate decompression of the response body
    # @return [Response] API response
    # @example
    #   client.delete("/lists/123")
    def delete(path, query: nil, body: nil, headers: nil)
      execute(Net::HTTP::Delete, path, query: query, body: body, headers: headers)
    end

    private

    attr_reader :api_key

    attr_reader :api_url

    attr_reader :api_version

    attr_reader :authorization_token

    attr_reader :config

    def execute(http_method, path, query:, body:, headers:)
      headers = {"authorization" => authorization_token}.merge!(headers || {})
      request = new_request(http_method, path: path, query: query, body: body, headers: headers)
      RequestExecutor.new(request, http_opts: config.http_opts, retries: config.retries).call
    end

    def new_request(http_method, path:, query:, body:, headers:)
      Request.new(http_method, url: api_url, path: path, query: query, body: body, headers: headers)
    end
  end
end
