# frozen_string_literal: true

module MailchimpAPI
  class Client
    API_VERSION = MailchimpAPI::API_VERSION

    include APIMethods
    include BatchMethods
    include PaginationMethods

    attr_reader :api_key, :api_url, :api_version, :authorization_token, :config

    def initialize(api_key:, http_opts: nil, retries: nil)
      raise ArgumentError, "Invalid api_key" unless /\w+-\w+/.match?(api_key) # <token>-<dc>
      dc = api_key.split("-", 2).last # initial api_key must have format

      @api_key = api_key
      @api_url = "https://#{dc}.api.mailchimp.com/#{API_VERSION}/"
      @authorization_token = "Bearer #{api_key}"
      @config = Config.new(http_opts: http_opts, retries: retries)
    end

    def post(path, query: nil, body: nil, headers: nil)
      execute(Net::HTTP::Post, path, query: query, body: body, headers: headers)
    end

    def get(path, query: nil, body: nil, headers: nil)
      execute(Net::HTTP::Get, path, query: query, body: body, headers: headers)
    end

    def patch(path, query: nil, body: nil, headers: nil)
      execute(Net::HTTP::Patch, path, query: query, body: body, headers: headers)
    end

    def put(path, query: nil, body: nil, headers: nil)
      execute(Net::HTTP::Put, path, query: query, body: body, headers: headers)
    end

    def delete(path, query: nil, body: nil, headers: nil)
      execute(Net::HTTP::Delete, path, query: query, body: body, headers: headers)
    end

    private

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
