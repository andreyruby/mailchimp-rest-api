# frozen_string_literal: true

module MailchimpAPI
  #
  # Stores client requests configuration
  #
  class Config
    # Default config options
    DEFAULTS = {
      http_opts: {}.freeze,
      retries: {enabled: true, count: 4, sleep: [0, 0.25, 0.75, 1.5].freeze}.freeze
    }.freeze

    attr_reader :http_opts, :retries

    # Initializes Config
    #
    # @param http_opts [Hash] Net::Http opts for all requests
    # @param retries [Hash] Retries configuration
    #
    # @return [Client] Initialized config object
    #
    def initialize(http_opts: nil, retries: {})
      @http_opts = http_opts.dup.freeze || DEFAULTS[:http_opts]
      @retries = DEFAULTS[:retries].merge(retries || {}).freeze

      freeze
    end
  end
end
