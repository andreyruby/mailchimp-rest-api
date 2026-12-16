# frozen_string_literal: true

module MailchimpAPI
  # Client class for interacting with the Mailchimp REST API
  # @api public
  class Client
    # Current API version
    API_VERSION = MailchimpAPI::API_VERSION

    # API key format: <token>-<dc>, where <dc> is the data center, e.g. "us21".
    # The data center becomes part of the API host name, so it is validated strictly.
    API_KEY_FORMAT = /\A[\w-]+-(?<dc>[a-z]+\d+)\z/i

    include APIMethods
    include BatchMethods

    # Initializes a new Mailchimp API client
    # @param api_key [String] Mailchimp API key in format <token>-<dc>, where <dc> is the data center, e.g. "us21"
    # @param http_opts [Hash] Optional HTTP client configuration
    # @param retries [Hash] Optional retry configuration (:enabled, :count, :sleep, :max_retry_after).
    #   Set :max_retry_after (seconds) to honour Retry-After headers up to that delay; a longer Retry-After stops
    #   retrying. nil (default) ignores Retry-After
    # @raise [ArgumentError] if api_key is invalid
    # @example
    #   client = MailchimpAPI::Client.new(api_key: "your-api-key-us21")
    def initialize(api_key:, http_opts: nil, retries: nil)
      match = API_KEY_FORMAT.match(api_key)
      raise ArgumentError, "Invalid api_key" unless match

      dc = match[:dc]

      @api_key = api_key
      @api_url = "https://#{dc}.api.mailchimp.com/#{API_VERSION}/"
      @authorization_token = "Bearer #{api_key}"
      @config = Config.new(http_opts: http_opts, retries: retries)
    end

    # Sends a POST request to the Mailchimp API
    # @param path [String] API endpoint path
    # @param query [Hash] Optional query parameters
    # @param body [Hash] Optional request body
    # @param headers [Hash] Optional request headers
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
    # @param headers [Hash] Optional request headers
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
    # @param headers [Hash] Optional request headers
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
    # @param headers [Hash] Optional request headers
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
    # @param headers [Hash] Optional request headers
    # @return [Response] API response
    # @example
    #   client.delete("/lists/123")
    def delete(path, query: nil, body: nil, headers: nil)
      execute(Net::HTTP::Delete, path, query: query, body: body, headers: headers)
    end

    # Instance representation string. Default was overwritten to hide the API key
    # @return [String] String representation of the client
    # @example
    #   client.inspect # => "#<MailchimpAPI::Client https://us21.api.mailchimp.com/3.0/>"
    def inspect
      "#<#{self.class.name} #{api_url}>"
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
