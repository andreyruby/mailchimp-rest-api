# frozen_string_literal: true

module MailchimpAPI
  # Base class for all REST APIs collections
  # @api private
  class Resource
    # @return current client
    attr_reader :client

    # Initializes Resource
    #
    # @param client [Client] current client
    #
    # @return [Collection] APIs collection
    #
    def initialize(client)
      @client = client
    end

    class << self
      # @return global client
      def client
        MailchimpAPI.client
      end
    end
  end
end
