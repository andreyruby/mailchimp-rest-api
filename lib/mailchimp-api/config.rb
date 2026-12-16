# frozen_string_literal: true

module MailchimpAPI
  # Internal class for storing and managing client configuration
  # @api private
  class Config
    # Default configuration options
    # @return [Hash] Frozen hash containing default settings
    DEFAULTS = {
      error_body_snippet_bytes: nil,
      http_opts: {}.freeze,
      retries: {enabled: true, count: 4, sleep: [0, 0.25, 0.75, 1.5].freeze}.freeze
    }.freeze

    # @return [Hash] HTTP client configuration options
    attr_reader :http_opts

    # @return [Hash] Retry configuration options
    attr_reader :retries

    # @return [Integer, nil] Bytes of a non-JSON error body to add to error messages (nil: none)
    attr_reader :error_body_snippet_bytes

    # Creates a new configuration instance
    # @param http_opts [Hash] Net::Http options for all requests
    # @param retries [Hash] Retry configuration options
    # @param error_body_snippet_bytes [Integer, nil] Bytes of a non-JSON error body to add to error messages
    # @return [Config] Frozen configuration instance
    # @example
    #   config = MailchimpAPI::Config.new(
    #     http_opts: { read_timeout: 30 },
    #     retries: { count: 3 }
    #   )
    def initialize(http_opts: nil, retries: {}, error_body_snippet_bytes: DEFAULTS[:error_body_snippet_bytes])
      @http_opts = http_opts.dup.freeze || DEFAULTS[:http_opts]
      @retries = DEFAULTS[:retries].merge(retries || {}).freeze
      @error_body_snippet_bytes = error_body_snippet_bytes

      freeze
    end
  end
end
